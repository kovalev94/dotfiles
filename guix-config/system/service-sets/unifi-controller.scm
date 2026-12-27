(define-module (guix-config system service-sets unifi-controller)
  #:use-module (guix gexp)
  #:use-module (gnu services)
  #:use-module (gnu services containers)
  #:use-module (guix-config channels)
  #:export (%unifi-controller-services))


;;; UniFi Network Application + MongoDB on rootless Podman, managed by
;;; Shepherd through oci-service-type.
;;;
;;; Usage in an operating-system:
;;;
;;;   (services (append %unifi-controller-services ...))
;;;
;;; Both containers live in the OCI network "unifi" and reach each other by
;;; container name (aardvark-dns): MONGO_HOST=unifi-db.  Data are stored in
;;; the named volumes "unifi-config" and "unifi-mongo-data" in the home
;;; of the user oci-container.
;;;
;;; Secrets are not stored in the repository. Create podman secret before first service
;;; start. Passwords must contain only [A-Za-z0-9] because MONGO_PASS ends up
;;; in a URL in system.properties.
;;;
;;; A secret is read when the container is created: after changing it
;;; restart the service (the container is created with --rm every time).

(define %unifi-image
  "lscr.io/linuxserver/unifi-network-application:10.6.111")
(define %mongo-image
  "docker.io/library/mongo:8.0.40")

(define %unifi-mongo-user "unifi")
(define %unifi-mongo-dbname "unifi")
(define %unifi-mongo-authsource "admin")

;; Memory.  Limits of Podman do not change the JVM heap, therefore MEM_LIMIT
;; and MEM_STARTUP (-Xmx/-Xms) are kept; --memory is the hard limit of
;; the cgroup (heap + metaspace + threads), --memory-reservation is the
;; soft one.
;;
(define %unifi-java-heap-mb "1024")

(define %unifi-db
  (oci-container-configuration
   (provision "unifi-db")
   (image %mongo-image)
   (network "unifi")
   (respawn? #t)
   (log-file "/var/log/unifi-db.log")
   ;; The official entrypoint adds --auth by itself when
   ;; MONGO_INITDB_ROOT_USERNAME is set.
   (command '("mongod" "--wiredTigerCacheSizeGB" "0.5"))
   (environment
    `(("MONGO_INITDB_ROOT_USERNAME" . "root")
      ("MONGO_USER" . ,%unifi-mongo-user)
      ("MONGO_DBNAME" . ,%unifi-mongo-dbname)
      ("MONGO_AUTHSOURCE" . ,%unifi-mongo-authsource)))
   (volumes
    `(("unifi-mongo-data" . "/data/db")
      (,(local-file
         (string-append %distro-root-directory
                        "/guix-config/system/aux-files/galahad/"
                        "unifi-controller/"
                        "init-mongo.sh"))
       . "/docker-entrypoint-initdb.d/init-mongo.sh:ro")))
   (extra-arguments
    '("--memory=1g"
      "--memory-reservation=768m"
      "--cpus=1"
      "--cpu-shares=256"
      "--secret=mongo_root_password,type=env,target=MONGO_INITDB_ROOT_PASSWORD"
      "--secret=mongo_password,type=env,target=MONGO_PASS"))))

(define %unifi-network-application
  (oci-container-configuration
   (provision "unifi-network-application")
   (image %unifi-image)
   (network "unifi")
   (respawn? #t)
   (log-file "/var/log/unifi-network-application.log")
   (requirement '(unifi-db))
   (environment
    `(("TZ" . "Asia/Novosibirsk")
      ("MONGO_USER" . ,%unifi-mongo-user)
      ("MONGO_HOST" . "unifi-db")
      ("MONGO_PORT" . "27017")
      ("MONGO_DBNAME" . ,%unifi-mongo-dbname)
      ("MONGO_AUTHSOURCE" . ,%unifi-mongo-authsource)
      ("MEM_LIMIT" . ,%unifi-java-heap-mb)
      ("MEM_STARTUP" . ,%unifi-java-heap-mb)))
   (ports
    '("8443:8443"                       ; web UI
      "8080:8080"                       ; device inform
      "6789:6789"                       ; mobile throughput test
      "3478:3478/udp"                   ; STUN
      "10001:10001/udp"                 ; AP discovery
      "5514:5514/udp"))                 ; remote syslog
   (volumes
    '(("unifi-config" . "/config")))
   (extra-arguments
    '("--memory=2g"
      "--memory-reservation=1536m"
      "--cpus=2"
      "--cpu-shares=512"
      "--secret=mongo_password,type=env,target=MONGO_PASS"))))

(define %unifi-controller-services
  (list
   (service oci-service-type
            (oci-configuration
             (runtime 'podman)))
   (simple-service 'unifi-controller-oci oci-service-type
                   (oci-extension
                    (networks
                     (list (oci-network-configuration
                            (name "unifi"))))
                    (volumes
                     (list (oci-volume-configuration
                            (name "unifi-config"))
                           (oci-volume-configuration
                            (name "unifi-mongo-data"))))
                    (containers
                     (list %unifi-db
                           %unifi-network-application))))))
