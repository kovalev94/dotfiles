;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Vitaliy Kovalev"
      user-mail-address "vitaliy.kovalev@eltex.loc")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
(setq doom-font (font-spec :family "Fira Mono" :size 11.0 :weight 'regular)
      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 11.0))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-dracula)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

;; Set dired work in async mode
(dired-async-mode 1)

;; Set evil work in minibuffer too
;;(setq evil-want-minibuffer t)

;; Set printing program
(setq pdf-misc-print-program-executable "lpr")

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
(with-eval-after-load 'vterm
  (setq vterm-max-scrollback 100000)
  (remove-hook 'vterm-mode-hook #'mode-line-invisible-mode))

;; Fix guix emacs pinned find path.
(setopt find-program "find")

(set-frame-parameter nil 'alpha-background 75)
(add-to-list 'default-frame-alist '(alpha-background . 75))

(defun toggle-background-transparency ()
  "Toggle background transparency of the current Emacs frame."
  (interactive)
  (let ((current-alpha (cdr (assoc 'alpha-background (frame-parameters)))))
    (if (/= current-alpha 100)
        (set-frame-parameter nil 'alpha-background 100) ; Set opaque
      (set-frame-parameter nil 'alpha-background 75)))) ; Set transparent (e.g., 75%)

(evil-define-key 'normal 'global (kbd "M-o") 'toggle-background-transparency)

(set-email-account! "Eltex"
                    '((mu4e-sent-folder       . "/Eltex/Отправленные")
                      (mu4e-drafts-folder     . "/Eltex/Черновики")
                      (mu4e-change-filenames-when-moving t)
                      (mu4e-update-interval (* 10 60))
                      (mu4e-trash-folder      . "/Eltex/Корзина")
                      (mu4e-refile-folder     . "/Eltex/Вся\ почта")
                      (smtpmail-smtp-user     . "vitaliy.kovalev@eltex.loc")
                      (mu4e-compose-signature . "---\nVitaliy Kovalev"))
                    t)

(setq mu4e-context-policy 'ask-if-none
      mu4e-compose-context-policy 'always-ask)

(with-eval-after-load 'mu4e
  (setq sendmail-program (executable-find "msmtp")
	send-mail-function #'smtpmail-send-it
	message-sendmail-f-is-evil t
	message-sendmail-extra-arguments '("--read-envelope-from")
	message-send-mail-function #'message-send-mail-with-sendmail))

(with-eval-after-load 'docker
  (require 'evil-collection-docker)
  (evil-collection-docker-setup)
  (setq display-buffer-alist
        (cons '("\\*docker-" display-buffer-same-window)
              display-buffer-alist)))

;; Opencode AI coding agent integration via agent-shell (ACP).
;; The opencode binary is installed from (guix-config packages ai);
;; authentication uses credentials from `opencode auth login'.
;; Start a session with M-x agent-shell-opencode-start-agent.
(use-package! agent-shell
  :ensure nil
  :commands (agent-shell agent-shell-opencode-start-agent)
  :init
  ;; Подключаем биндинги evil-collection конкретно для agent-shell
  (with-eval-after-load 'evil-collection
    (evil-collection-init '(agent-shell)))
  :config
  ;; Запуск OpenCode по умолчанию при вызове M-x agent-shell
  (setq agent-shell-preferred-agent-config
        (agent-shell-opencode-make-agent-config))
  (setq agent-shell-session-restore-verbosity 'full))

(use-package! telephone-line
  :init
  (setq telephone-line-height 28)

  ;; Плавные градиентные разделители между блоками
  (setq telephone-line-primary-left-separator 'telephone-line-gradient
        telephone-line-secondary-left-separator 'telephone-line-gradient
        telephone-line-primary-right-separator 'telephone-line-gradient
        telephone-line-secondary-right-separator 'telephone-line-gradient)

  ;; 1. Название буфера (для EXWM/спецбуферов) или путь от корня проекта (для файлов) + статус read-only
  (telephone-line-defsegment* my/tl-buffer-id ()
                              (let* ((file (buffer-file-name))
                                     (proj (when (fboundp 'doom-project-root) (doom-project-root)))
                                     (ro (if buffer-read-only " " ""))
                                     (mod (if (and file (buffer-modified-p)) " ●" ""))
                                     (name (if (and file proj (file-in-directory-p file proj))
                                               (concat (propertize (file-name-nondirectory (directory-file-name proj)) 'face 'bold)
                                                       "/"
                                                       (file-relative-name file proj))
                                             (propertize (buffer-name) 'face 'bold))))
                                (concat ro name mod)))

  ;; 2. Размер буфера + позиция (0  1:0 All / 6.2k  146:0 Bot)
  (telephone-line-defsegment* my/tl-size-pos ()
                              (format-mode-line '("%I  %l:%c %p")))

  ;; 3. Воркспейсы Doom ([0|1|2|3|4|5|6|7])
  (telephone-line-defsegment* my/tl-workspaces ()
                              (when (and (bound-and-true-p persp-mode)
                                         (fboundp '+workspace-list-names))
                                (let* ((names (+workspace-list-names))
                                       (curr (safe-persp-name (get-current-persp))))
                                  (concat "["
                                          (mapconcat
                                           (lambda (n)
                                             (if (equal n curr)
                                                 (propertize n 'face '(:weight bold :underline t))
                                               n))
                                           names "|")
                                          "]"))))

  ;; 4. Почта mu4e (2462/2462)
  (telephone-line-defsegment* my/tl-mu4e ()
                              (when (bound-and-true-p mu4e-alert-mode-line)
                                (string-trim (format-mode-line mu4e-alert-mode-line))))

  ;; 5. Ошибки Flycheck / Flymake
  (telephone-line-defsegment* my/tl-checker ()
                              (cond
                               ((bound-and-true-p flycheck-mode)
                                (pcase flycheck-last-status-change
                                  ('finished (let-alist (flycheck-count-errors flycheck-current-errors)
                                               (when (or .error .warning)
                                                 (propertize (format "E:%s W:%s" (or .error 0) (or .warning 0))
                                                             'face 'error))))
                                  ('running "*")))
                               ((bound-and-true-p flymake-mode)
                                (format-mode-line flymake-mode-line-format))))

  ;; 6. Дата и время
  (telephone-line-defsegment* my/tl-time ()
                              (format-time-string "%a, %d %B %Y, %H:%M"))

  ;; Раскладка блоков
  (setq telephone-line-lhs
        '((evil   . (telephone-line-evil-tag-segment))
          (accent . (my/tl-buffer-id))
          (nil    . (my/tl-size-pos))))

  (setq telephone-line-rhs
        '((nil    . (my/tl-mu4e
                     my/tl-workspaces
                     my/tl-checker))
          (accent . (telephone-line-major-mode-segment
                     telephone-line-vc-segment))
          (evil   . (my/tl-time))))

  ;; Контрастная палитра под Dracula (градиент плавно свяжет эти цвета)
  (custom-set-faces!
    '(mode-line :background "#3b3f51" :foreground "#f8f8f2" :weight bold)
    '(mode-line-inactive :background "#1e1f29" :foreground "#6272a4")
    '(telephone-line-accent-active :background "#6272a4" :foreground "#f8f8f2" :weight bold)
    '(telephone-line-accent-inactive :background "#282a36" :foreground "#6272a4")
    '(telephone-line-evil-normal :background "#50fa7b" :foreground "#1e1f29" :weight bold)
    '(telephone-line-evil-insert :background "#8be9fd" :foreground "#1e1f29" :weight bold)
    '(telephone-line-evil-visual :background "#ffb86c" :foreground "#1e1f29" :weight bold)
    '(telephone-line-evil-replace :background "#ff5555" :foreground "#f8f8f2" :weight bold))

  :config
  (telephone-line-mode 1))
