(define-module (guix-config ssh)
  #:use-module (gnu home services ssh)
  #:export (vpn-servers
            work-machines
            personal-machines
            my-version-control
            ipoint))


(define vpn-servers
  (list
   ;; VPN server
   (openssh-host
    (name "vpnserv")
    (host-name "mgmt.lrn.kvp-services.xyz")
    (user "vpn_admin")
    (port 56713)
    (identity-file "~/.ssh/keys/vpnserv"))))

(define work-machines
  (list
   ;; Gawain Work PC
   (openssh-host
    (name "gawain.*")
    (user "vitaliy.kovalev")
    (port 22)
    (identity-file "~/.ssh/keys/gawain"))
   ;; My MES2308P
   (openssh-host
    (name "mes.kovalev")
    (user "vitaliy.kovalev")
    (port 22))
   ;; Gilab
   (openssh-host
    (name "gitlab.eltex.loc")
    (user "vitaliy.kovalev")
    (port 22)
    (identity-file "~/.ssh/keys/gitlab-work"))
   ;; Other work machines
   (openssh-host
    (name "*.tester.uc")
    (user "vitaliy.kovalev")
    (identity-file "~/.ssh/keys/eltex-nightmares"))
   ;; General settings
   (openssh-host
    (match-criteria "all")
    (extra-content
     "  CanonicalizeHostname always
  CanonicalDomains tester.uc kovalev.tester.uc
  CanonicalizeMaxDots 5
  IdentitiesOnly yes"))))

(define personal-machines
  (list
   ;; Orange Pi R1+ LTS
   (openssh-host
    (name "lancelot")
    (host-name "lancelot")
    (user "suzaku")
    (port 57133)
    (identity-file "~/.ssh/keys/lancelot"))
   ;; Syncting and knightmares wireguard
   (openssh-host
    (name "damocles")
    (host-name "damocles")
    (user "schneizel")
    (port 13131)
    (identity-file "~/.ssh/keys/knightmares"))))


(define my-version-control
  (list
   (openssh-host
    (name "github.com")
    (identity-file "~/.ssh/keys/github"))))

(define ipoint
  (list
   (openssh-host
    (name "ipoint-*")
    (port 57655)
    (user "lanadmin")
    (identity-file "~/.ssh/keys/ipoint"))))
