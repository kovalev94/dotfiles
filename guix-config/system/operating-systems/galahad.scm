(define-module (guix-config system operating-systems galahad)
  #:use-module (guix gexp)
  #:use-module (gnu system)
  #:use-module (gnu system shadow)
  #:use-module (gnu system linux-initrd)
  #:use-module (gnu system file-systems)
  #:use-module (gnu system mapped-devices)
  #:use-module (gnu bootloader)
  #:use-module (gnu bootloader grub)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu services dns)
  #:use-module (gnu services networking)
  #:use-module (gnu services ssh)
  #:use-module (gnu services sysctl)
  #:use-module (gnu services vpn)
  #:use-module (nongnu packages linux)
  #:use-module (guix-config channels)
  #:use-module (guix-config keyboard)
  #:use-module (guix-config system service-sets unifi-controller)
  #:use-module (guix-config system operating-systems base)
  #:export (galahad-system))


;;; Router/firewall/DHCP/DNS server (HP ProLiant DL20 Gen10),
;;; replacement of the MikroTik/OpenWrt router.
;;;
;;; Ports: eno1 -> wan1, eno2 -> wan2 (DHCP from the providers),
;;; ens1f0 -> sfp0 and ens1f1 -> sfp1 (both enslaved to the bridge br0,
;;; VLAN trunk).  All VLAN interfaces are created on top of br0.
;;; Correct the names in the static-networking below if the real
;;; ones differ.
;;;
;;; Networks (VLAN id, subnet, router address):
;;;   mgmt      20  192.168.110.0/27    192.168.110.1    no DHCP, no internet
;;;   cameras   23  192.168.110.32/28   192.168.110.33   no internet
;;;   managers  27  192.168.110.128/26  192.168.110.129
;;;   purchases 26  192.168.110.192/26  192.168.110.193
;;;   work      24  192.168.111.0/25    192.168.111.1
;;; Reserved, not configured yet:
;;;   192.168.110.48/28, 192.168.110.64/26, 192.168.111.128/25
;;;
;;; Manual steps (secrets are not stored in the repository):
;;;   - put the WireGuard private key to /etc/wireguard/private.key
;;;     (owner root, mode 0400);
;;;   - set the password for the user "bismark".
(define lanadmin-username "bismark")

(define galahad-system
  (operating-system
   (inherit %my-base-system)
   (host-name "galahad")

   (kernel linux)
   ;; IPv6 is completely disabled.
   (kernel-arguments
    (cons "ipv6.disable=1" %default-kernel-arguments))

   (initrd-modules (cons* "raid1"
                          (base-initrd-modules
                           (operating-system-kernel this-operating-system))))

   (bootloader
     (bootloader-configuration
       (bootloader grub-efi-bootloader)
       (targets '("/boot/efi" "/boot/efi2"))
       (keyboard-layout %my-kb-layout)))

   (users
    (cons*
     (user-account
      (name lanadmin-username)
      (comment "Lan Administrator")
      (uid 1000)
      (group "users")
      (home-directory (string-append "/home/" lanadmin-username))
      (supplementary-groups '("wheel" "netdev")))
     %base-user-accounts))

   (sudoers-file
    (plain-file "sudoers"
                (string-append
                 (plain-file-content %sudoers-specification)
                 "\n" lanadmin-username " ALL=(root) NOPASSWD: /run/privileged/bin/passwd " lanadmin-username "\n")))

   (services
    (append
     (list
      (service static-networking-service-type
               (list
                (static-networking
                 (links
                  (list
                   ;; A link without TYPE is an existing interface: it is
                   ;; found by NAME and changed by link-set with ARGUMENTS.
                   ;; ((name . "wan1")) is (link-set "eno1" #:name "wan1").
                   (network-link
                    (name "eno1")
                    (arguments '((name . "wan1")))
                    (mac-address "f0:a7:31:bd:a7:7d"))
                   (network-link
                    (name "eno2")
                    (arguments '((name . "wan2"))))
                   ;; The bridge must exist before ports are enslaved to it.
                   ;; (link-add "br0" "bridge") + link-set up.
                   (network-link
                    (name "br0")
                    (type 'bridge)
                    (arguments '()))
                   ;; Rename SFP ports, enslave them to br0 and bring up:
                   ;; (link-set "ens1f0" #:name "sfp0" #:master "br0" #:up #t).
                   (network-link
                    (name "ens1f0")
                    (arguments '((name . "sfp0")
                                 (master . "br0")
                                 (up . #t))))
                   (network-link
                    (name "ens1f1")
                    (arguments '((name . "sfp1")
                                 (master . "br0")
                                 (up . #t))))
                   ;; A link with TYPE is created: (link-add "mgmt" "vlan"
                   ;; #:type-args '((id . 20) (link . "br0"))).
                   (network-link
                    (name "mgmt")
                    (type 'vlan)
                    (arguments '((id . 20) (link . "br0"))))
                   (network-link
                    (name "cameras")
                    (type 'vlan)
                    (arguments '((id . 23) (link . "br0"))))
                   (network-link
                    (name "work")
                    (type 'vlan)
                    (arguments '((id . 24) (link . "br0"))))
                   (network-link
                    (name "purchases")
                    (type 'vlan)
                    (arguments '((id . 26) (link . "br0"))))
                   (network-link
                    (name "managers")
                    (type 'vlan)
                    (arguments '((id . 27) (link . "br0"))))))
                 (addresses
                  (list
                   (network-address
                    (device "mgmt")
                    (value "192.168.110.1/27"))
                   (network-address
                    (device "cameras")
                    (value "192.168.110.33/28"))
                   (network-address
                    (device "work")
                    (value "192.168.111.1/25"))
                   (network-address
                    (device "purchases")
                    (value "192.168.110.193/26"))
                   (network-address
                    (device "managers")
                    (value "192.168.110.129/26"))))
                 ;; The router resolves names through its own dnsmasq.
                 (name-servers '("127.0.0.1")))))

      ;; DHCP client only for wan1 and wan2; resolv.conf is managed by static-networking.
      (service dhcpcd-service-type
               (dhcpcd-configuration
                (interfaces '("wan1" "wan2"))
                (no-hook '("resolv.conf"))
                (extra-content "ipv4only")
                (shepherd-provision '(dhcpcd-wan))
                (shepherd-requirement '(networking))))

      (service dnsmasq-service-type
               (dnsmasq-configuration
                ;; Upstream is only 8.8.8.8 (peerdns 0 in OpenWrt).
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
                       "--dhcp-leasefile=/var/lib/misc/dnsmasq.leases"
                       ;; DNS on every VLAN.
                       "--interface=mgmt"
                       "--interface=cameras"
                       "--interface=work"
                       "--interface=purchases"
                       "--interface=managers"
                       ;; DHCP: the whole subnet except the router address,
                       ;; none in mgmt.
                       "--dhcp-range=interface:cameras,192.168.110.34,192.168.110.46,255.255.255.240,12h"
                       "--dhcp-range=interface:work,192.168.111.2,192.168.111.126,255.255.255.128,12h"
                       "--dhcp-range=interface:purchases,192.168.110.194,192.168.110.254,255.255.255.192,12h"
                       "--dhcp-range=interface:managers,192.168.110.130,192.168.110.190,255.255.255.192,12h"
                       "--dhcp-host=5c:c5:63:69:31:af,192.168.110.43,intercom-panel"))))

      (service wireguard-service-type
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

      ;; The router must forward packets.
      (simple-service 'galahad-sysctl sysctl-service-type
                      '(("net.ipv4.ip_forward" . "1"))))

     %unifi-controller-services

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

   (mapped-devices
    (list
     (mapped-device
      (source '("/dev/sda2" "/dev/sdb2"))
      (target "/dev/md0")
      (type raid-device-mapping))))

   (file-systems
   (cons* (file-system
            (mount-point "/")
            (device (file-system-label "guix-root"))
            (type "ext4")
            (dependencies mapped-devices))
          (file-system
            (mount-point "/boot/efi")
            (device (file-system-label "EFI1"))
            (type "vfat")
            (mount-may-fail? #t))
          (file-system
            (mount-point "/boot/efi2")
            (device (file-system-label "EFI2"))
            (type "vfat")
            (mount-may-fail? #t))
          %base-file-systems))

  (swap-devices
   (list (swap-space
          (target (file-system-label "guix-swap"))
          (dependencies mapped-devices))))))


galahad-system
