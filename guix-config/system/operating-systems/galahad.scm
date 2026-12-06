(define-module (guix-config system operating-systems galahad)
  #:use-module (guix gexp)
  #:use-module (gnu system)
  #:use-module (gnu system shadow)
  #:use-module (gnu system file-systems)
  #:use-module (gnu system mapped-devices)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu services dns)
  #:use-module (gnu services networking)
  #:use-module (gnu services ssh)
  #:use-module (gnu services sysctl)
  #:use-module (gnu services vpn)
  #:use-module (guix-config channels)
  #:use-module (guix-config system operating-systems base)
  #:use-module (ice-9 match)
  #:use-module (srfi srfi-1)
  #:export (galahad-system))


;;; Router/firewall/DHCP/DNS server (HP ProLiant DL20 Gen10),
;;; replacement of the MikroTik/OpenWrt router.
;;;
;;; Ports: eno1 -> wan (DHCP from the provider), eno2 -> lan (VLAN trunk).
;;; The original names are renamed at boot by static-networking; correct
;;; "eno1"/"eno2" below if the real names differ.
;;;
;;; Manual steps (secrets are not stored in the repository):
;;;   - put the WireGuard private key to /etc/wireguard/private.key
;;;     (owner root, mode 0400);
;;;   - set the password for the user "bismark".

(define %galahad-wan-device "eno1")
(define %galahad-lan-device "eno2")

;; Each entry: (name vlan-id router-address prefix-length dhcp)
;; where dhcp is #f (no DHCP) or (first-address last-address netmask).
;; Reserved, not configured yet:
;;   192.168.110.48/28, 192.168.110.64/26, 192.168.111.128/25
(define %galahad-vlans
  '(("mgmt"      20 "192.168.110.1"   27 #f)
    ("cameras"   23 "192.168.110.33"  28
     ("192.168.110.34" "192.168.110.46" "255.255.255.240"))
    ("work"      24 "192.168.111.1"   25
     ("192.168.111.2" "192.168.111.126" "255.255.255.128"))
    ("purchases" 26 "192.168.110.193" 26
     ("192.168.110.194" "192.168.110.254" "255.255.255.192"))
    ("managers"  27 "192.168.110.129" 26
     ("192.168.110.130" "192.168.110.190" "255.255.255.192"))))

(define %galahad-mapped-devices
  (list
   (mapped-device
    (source "Guix")
    (targets (list "Guix-Root" "Guix-Swap"))
    (type lvm-device-mapping))))

(define %galahad-networking
  (static-networking
   (links
    (append
     (list
      ;; Rename the physical ports.
      (network-link
       (name %galahad-wan-device)
       (arguments '((name . "wan"))))
      (network-link
       (name %galahad-lan-device)
       (arguments '((name . "lan"))))
      ;; The trunk must be up for the VLAN interfaces to get a carrier.
      (network-link
       (name "lan")
       (arguments '((up . #t)))))
     (map (match-lambda
            ((vlan-name vlan-id . _)
             (network-link
              (name vlan-name)
              (type 'vlan)
              (arguments `((id . ,vlan-id)
                           (link . "lan"))))))
          %galahad-vlans)))
   (addresses
    (map (match-lambda
           ((vlan-name _ address prefix . _)
            (network-address
             (device vlan-name)
             (value (format #f "~a/~a" address prefix)))))
         %galahad-vlans))
   ;; The router resolves names through its own dnsmasq.
   (name-servers '("127.0.0.1"))))

(define %galahad-dnsmasq
  (dnsmasq-configuration
   ;; Upstream is only 8.8.8.8, DHCP DNS on wan is ignored (peerdns 0).
   (no-resolv? #t)
   (servers '("8.8.8.8"))
   (locals '("/ipoint-lan/"))
   (host-records '("unifi,unifi.office.ipoint-lan,10.10.113.1"))
   (cache-size 1000)
   ;; Equal to "bogus-priv" of OpenWrt.
   (forward-private-reverse-lookup? #f)
   ;; IPv6 is disabled on the system.
   (ipv6? #f)
   (extra-options
    (append
     (list "--domain-needed"
           "--localise-queries"
           "--stop-dns-rebind"
           "--rebind-localhost-ok"
           "--expand-hosts"
           "--domain=office.ipoint-lan"
           "--dhcp-authoritative"
           "--edns-packet-max=1232"
           "--quiet-dhcp"
           "--bind-dynamic"
           "--dhcp-leasefile=/var/lib/misc/dnsmasq.leases")
     ;; DNS on every VLAN...
     (map (match-lambda
            ((vlan-name . _)
             (string-append "--interface=" vlan-name)))
          %galahad-vlans)
     ;; ...DHCP (whole subnet except the router address) everywhere
     ;; except mgmt.
     (filter-map (match-lambda
                   ((vlan-name _ _ _ #f) #f)
                   ((vlan-name _ _ _ (first last netmask))
                    (format #f "--dhcp-range=interface:~a,~a,~a,~a,12h"
                            vlan-name first last netmask)))
                 %galahad-vlans)))))

(define %galahad-wireguard
  (wireguard-configuration
   (interface "unifi_cntrl_vpn")
   (addresses '("10.10.113.2/29"))
   (port 51833)
   ;; The key is placed manually, a new one must not be generated.
   (private-key "/etc/wireguard/private.key")
   (bootstrap-private-key? #f)
   (peers
    (list
     (wireguard-peer
      (name "unifi-controller")
      (public-key "rKUcd4eKCXDfa+FIpsJIL6KyDAYk2Q2wvbRXV/QEpTQ=")
      (endpoint "176.126.103.60:51833")
      (allowed-ips '("10.10.113.0/29"
                     "10.10.113.16/28"
                     "192.168.112.0/23"
                     "192.168.114.0/23"))
      (keep-alive 20))))))

(define galahad-system
  (operating-system
   (inherit %my-base-system)
   (host-name "galahad")

   ;; IPv6 is completely disabled.
   (kernel-arguments
    (cons "ipv6.disable=1" %default-kernel-arguments))

   (users
    (cons*
     (user-account
      (name "bismark")
      (comment "Bismark")
      (uid 1000)
      (group "users")
      (home-directory "/home/bismark")
      (supplementary-groups '("wheel" "netdev")))
     %base-user-accounts))

   (services
    (append
     (list
      (service static-networking-service-type
               (list %galahad-networking))
      ;; DHCP client only for wan; resolv.conf is managed by static-networking.
      (service dhcpcd-service-type
               (dhcpcd-configuration
                (interfaces '("wan"))
                (no-hook '("resolv.conf"))
                (extra-content "ipv4only")
                (shepherd-provision '(dhcpcd-wan))
                (shepherd-requirement '(networking))))
      (service dnsmasq-service-type %galahad-dnsmasq)
      (service wireguard-service-type %galahad-wireguard)
      ;; The router must forward packets.
      (simple-service 'galahad-sysctl sysctl-service-type
                      '(("net.ipv4.ip_forward" . "1"))))
     (modify-services (operating-system-user-services %my-base-system)
                      (delete network-manager-service-type)
                      (openssh-service-type
                       config => (openssh-configuration
                                  (inherit config)
                                  (port-number 57655)
                                  (password-authentication? #f)
                                  (authorized-keys
                                   `(("bismark"
                                      ,(local-file
                                        (string-append
                                         %distro-root-directory
                                         "/guix-config/system/aux-files/galahad/ssh/bismark.pub")))))))
                      (nftables-service-type
                       config => (nftables-configuration
                                  (ruleset
                                   (local-file
                                    (string-append
                                     %distro-root-directory
                                     "/guix-config/system/aux-files/galahad/nftables/rules"))))))))

   ;; No separate /home on this server.
   (mapped-devices %galahad-mapped-devices)

   (file-systems
    (cons*
     (file-system
      (mount-point "/")
      (device "/dev/mapper/Guix-Root")
      (dependencies %galahad-mapped-devices)
      (type "ext4"))
     (file-system
      (mount-point "/boot/efi")
      (device (file-system-label "EFI"))
      (type "vfat"))
     %base-file-systems))

   (swap-devices
    (list
     (swap-space
      (target "/dev/mapper/Guix-Swap")
      (dependencies %galahad-mapped-devices))))))


galahad-system
