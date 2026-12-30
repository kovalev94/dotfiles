;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Vitaliy Kovalev"
      user-mail-address "kvp94best@gmail.com")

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

;;Don't work now, hope will work when move from doom emacs
(with-eval-after-load 'bluetooth (evil-collection-bluetooth-setup))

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

(set-email-account! "Gmail"
                    '((mu4e-sent-folder       . "/Gmail/[Gmail]/Отправленные")
                      (mu4e-drafts-folder     . "/Gmail/[Gmail]/Черновики")
                      (mu4e-change-filenames-when-moving t)
                      (mu4e-update-interval (* 10 60))
                      (mu4e-trash-folder      . "/Gmail/[Gmail]/Корзина")
                      (mu4e-refile-folder     . "/Gmail/[Gmail]/Вся почта")
                      (smtpmail-smtp-user     . "kvp94best@gmail.com")
                      (mu4e-compose-signature . "---\nKovalev Vitaliy"))
                    t)

(set-email-account! "Yandex"
                    '((mu4e-sent-folder       . "/Yandex/Отправленные")
                      (mu4e-drafts-folder     . "/Yandex/Черновики")
                      (mu4e-change-filenames-when-moving t)
                      (mu4e-update-interval (* 10 60))
                      (mu4e-trash-folder      . "/Yandex/Удаленные")
                      (mu4e-refile-folder     . "/Yandex/Вся почта")
                      (smtpmail-smtp-user     . "kovalev.kovalev94@yandex.ru")
                      (mu4e-compose-signature . "---\nKovalev Vitaliy"))
                    t)

(set-email-account! "Apple"
                    '((mu4e-sent-folder       . "/Apple/Sent Messages")
                      (mu4e-drafts-folder     . "/Apple/Drafts")
                      (mu4e-change-filenames-when-moving t)
                      (mu4e-update-interval (* 10 60))
                      (mu4e-trash-folder      . "/Apple/Deleted Messages")
                      (mu4e-refile-folder     . "/Apple/All mail")
                      (smtpmail-smtp-user     . "kovalev_94@icloud.com")
                      (mu4e-compose-signature . "---\nKovalev Vitaliy"))
                    t)

(setq mu4e-context-policy 'ask-if-none
      mu4e-compose-context-policy 'always-ask)

(with-eval-after-load 'mu4e
  (setq sendmail-program (executable-find "msmtp")
	send-mail-function #'smtpmail-send-it
	message-sendmail-f-is-evil t
	message-sendmail-extra-arguments '("--read-envelope-from")
	message-send-mail-function #'message-send-mail-with-sendmail))
;; Fix magit and maybe others autoloads for doom
(when (featurep 'guix-emacs)
  (guix-emacs-autoload-packages))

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

;;; Modeline: telephone-line (замена doom-modeline).
;;; Раскладка повторяет doom-modeline 'main' с настройками модуля
;;; :ui modeline (modules/ui/modeline/config.el). Сегменты, которые Doom
;;; отключал (github, mu4e), добавлены как условные —
;;; показываются только когда соответствующий режим/данные активны.
;;; Имя буфера — относительно корня проекта (relative-from-project);
;;; кодировка/eol — только не-дефолтные; иконка файла/режима — nerd-icons.
;;; Переходы между блоками — градиент (`telephone-line-gradient`).
;;; EXWM-воркспейсы, батарея, время и прочее приходят через
;;; `global-mode-string` (`exwm-modeline-mode`, `display-battery-mode`,
;;; `display-time-mode`), который рендерит
;;; `telephone-line-misc-info-segment`.
(use-package! telephone-line
  :demand t
  :config
  ;; Градиентные переходы между блоками.
  (setq telephone-line-primary-left-separator 'telephone-line-gradient
        telephone-line-secondary-left-separator 'telephone-line-gradient
        telephone-line-primary-right-separator 'telephone-line-gradient
        telephone-line-secondary-right-separator 'telephone-line-gradient)

  ;; buffer-info: иконка + состояние (modified/read-only) + имя буфера
  ;; относительно корня проекта (doom-modeline-buffer-file-name-style
  ;; 'relative-from-project).
  (telephone-line-defsegment* my/tl-buffer-info ()
    (let* ((file (buffer-file-name))
           (root (and file (fboundp 'doom-project-root) (doom-project-root)))
           (name (cond
                  ((and file root) (file-relative-name file root))
                  (file (abbreviate-file-name file))
                  (t (buffer-name))))
           (state (cond ((and file (buffer-modified-p)) "● ")
                        (buffer-read-only "")
                        (t "")))
           (icon (if (and file (fboundp 'nerd-icons-icon-for-file))
                     (concat (nerd-icons-icon-for-file file) " ")
                   "")))
      (concat icon state name)))

  ;; buffer-position: строка:столбец + процент.
  (telephone-line-defsegment* my/tl-position ()
    (format-mode-line '("%l:%c %p")))

  ;; check: flycheck/flymake, «simple»-стиль как у doom-modeline.
  (telephone-line-defsegment* my/tl-check ()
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

  ;; Режимы, в которых показывается счётчик слов (как
  ;; doom-modeline-continuous-word-count-modes).
  (defvar my/tl-word-count-modes '(markdown-mode gfm-mode org-mode)
    "Major modes where the word count is shown.")

  ;; eldoc: сигнатура/инфо от eldoc (в т. ч. LSP) — условно.
  (telephone-line-defsegment* my/tl-eldoc ()
    (when (and (bound-and-true-p eldoc-mode)
               (bound-and-true-p eldoc-mode-line-string)
               (not (string-empty-p (format-mode-line eldoc-mode-line-string))))
      (concat " " (format-mode-line eldoc-mode-line-string) " ")))

  ;; remote-host: хост для удалённых буферов — условно.
  (telephone-line-defsegment* my/tl-remote-host ()
    (when (and default-directory (file-remote-p default-directory))
      (concat " @" (file-remote-p default-directory 'host) " ")))

  ;; word-count: число слов в режимах из `my/tl-word-count-modes` — условно.
  (telephone-line-defsegment* my/tl-word-count ()
    (when (member major-mode my/tl-word-count-modes)
      (format " %dW " (count-words (point-min) (point-max)))))

  ;; selection-info: выделение (chars/lines/block) — условно.
  (telephone-line-defsegment* my/tl-selection ()
    (when (and (or mark-active
                   (and (bound-and-true-p evil-local-mode) (eq evil-state 'visual)))
               (not (minibufferp)))
      (let* ((evil-visual (and (bound-and-true-p evil-local-mode)
                               (eq evil-state 'visual)))
             (beg (if evil-visual evil-visual-beginning (region-beginning)))
             (end (if evil-visual evil-visual-end (region-end)))
             (lines (count-lines beg end))
             (chars (- end beg))
             (block (or (bound-and-true-p rectangle-mark-mode)
                        (and (bound-and-true-p evil-visual-selection)
                             (eq 'block evil-visual-selection))))
             (cols (abs (- (save-excursion (goto-char end) (current-column))
                           (save-excursion (goto-char beg) (current-column))))))
        (format " %s "
                (cond
                 (block (format "%dx%dB" lines cols))
                 ((and (bound-and-true-p evil-visual-selection)
                       (eq evil-visual-selection 'line))
                  (format "%dL" lines))
                 ((> lines 1) (format "%dC %dL" chars lines))
                 (t (format "%dC" chars)))))))

  ;; compilation: идёт компиляция — условно.
  (telephone-line-defsegment* my/tl-compilation ()
    (when (bound-and-true-p compilation-in-progress)
      " [Compiling] "))

  ;; lsp: состояние LSP (eglot / lsp-mode / citre) — условно.
  (telephone-line-defsegment* my/tl-lsp ()
    (cond
     ((bound-and-true-p eglot--managed-mode)
      (concat " LSP"
              (if (> (or (bound-and-true-p eglot--pending-actions) 0) 0) "●" "")
              " "))
     ((bound-and-true-p lsp-mode) " LSP ")
     ((bound-and-true-p citre-mode) " tags ")))

  ;; buffer-encoding: кодировка/eol, только не-дефолтные (nondefault).
  (telephone-line-defsegment* my/tl-encoding ()
    (let* ((eol (coding-system-eol-type buffer-file-coding-system))
           (eol-part (when (and (memq eol '(0 1 2)) (not (equal eol 0)))
                       (pcase eol (0 "LF") (1 "CRLF") (2 "CR"))))
           (sys (coding-system-plist buffer-file-coding-system))
           (cat (plist-get sys :category))
           (sym (if (memq cat '(coding-category-undecided coding-category-utf-8))
                    'utf-8
                  (plist-get sys :name)))
           (sys-part (when (and (not (eq cat 'coding-category-undecided))
                                (not (eq sym 'utf-8)))
                       (upcase (symbol-name sym)))))
      (when (or eol-part sys-part)
        (concat " " (string-join (delq nil (list eol-part sys-part)) " ") " "))))

  ;; workspaces: воркспейсы EXWM (exwm-modeline) — свой блок.
  (telephone-line-defsegment* my/tl-workspaces ()
    (when (bound-and-true-p exwm-modeline-mode)
      (let ((s (string-trim (or (frame-parameter nil 'exwm-modeline--string) ""))))
        (unless (string-empty-p s) (concat " " s " ")))))

  ;; time: дата/время (display-time) — свой блок.
  (telephone-line-defsegment* my/tl-time ()
    (when (bound-and-true-p display-time-mode)
      (let ((s (string-trim (or display-time-string ""))))
        (unless (string-empty-p s) (concat " " s " ")))))

  ;; process: `mode-line-process` (char:, :run и т. п.) — условно.
  (telephone-line-defsegment* my/tl-process ()
    (let ((s (string-trim (format-mode-line mode-line-process))))
      (unless (string-empty-p s) (concat " " s " "))))

  ;; minor-modes: активные минорные режимы (лайтеры) — условно.
  (telephone-line-defsegment* my/tl-minor-modes ()
    (when (boundp 'mode-line-minor-modes)
      (let ((s (string-trim (format-mode-line mode-line-minor-modes))))
        (unless (string-empty-p s) (concat " " s " ")))))

  ;; persp-name: текущий воркспейс/перспектива (persp-mode) — условно.
  (telephone-line-defsegment* my/tl-persp-name ()
    (when (and (bound-and-true-p persp-mode)
               (fboundp 'safe-persp-name)
               (fboundp 'get-current-persp))
      (let ((name (safe-persp-name (get-current-persp))))
        (unless (and (boundp 'persp-nil-name) (string= persp-nil-name name))
          (concat " " name " ")))))

  ;; mu4e: число непрочитанных писем — условно.
  (telephone-line-defsegment* my/tl-mu4e ()
    (let ((n (cond ((and (bound-and-true-p mu4e-alert-mode-line)
                         (numberp mu4e-alert-mode-line))
                    mu4e-alert-mode-line)
                   ((and (bound-and-true-p mu4e-modeline-mode)
                         (fboundp 'mu4e-bookmark-favorite))
                    (plist-get (mu4e-bookmark-favorite) :unread)))))
      (when (and n (> n 0))
        (concat " " (if (> n 99) "99+" (number-to-string n)) " "))))

  ;; github: число непрочитанных уведомлений (нужны `async' и `ghub').
  (defvar my/tl-github-number nil
    "Число непрочитанных уведомлений GitHub (nil — ещё не получено).")
  (defun my/tl-github-fetch (&rest _)
    "Асинхронно обновить `my/tl-github-number'."
    (when (and (require 'async nil t) (require 'ghub nil t))
      (async-start
       `(lambda ()
          ,(async-inject-variables "\\`\\(load-path\\|auth-sources\\)\\'")
          (when (require 'ghub nil t)
            (with-timeout (10)
              (ignore-errors
                (let* ((host (alist-get 'github ghub-default-host-alist))
                       (username (and host (ghub--username host)))
                       (token (and username
                                   (or (ghub--token host username 'forge t)
                                       (ghub--token host username 'ghub t)))))
                  (when (and host username token)
                    (ghub-get "/notifications" '((notifications . t))
                              :host host :username username :auth token
                              :unpaginate t :noerror t)))))))
       (lambda (result) (setq my/tl-github-number (length result))))))
  (run-with-idle-timer 30 600 #'my/tl-github-fetch)

  (telephone-line-defsegment* my/tl-github ()
    (when (numberp my/tl-github-number)
      (concat " "
              (if (fboundp 'nerd-icons-octicon)
                  (nerd-icons-octicon "nf-oct-mark_github")
                "GH")
              " "
              (cond ((<= my/tl-github-number 0) "")
                    ((> my/tl-github-number 99) "99+")
                    (t (number-to-string my/tl-github-number)))
              " ")))

  ;; Раскладка блоков (LHS/RHS), как doom-modeline 'main'.
  ;; `base' — нейтральная группа (фон `mode-line'), даёт фон `position'.
  (setq telephone-line-lhs
        '((evil   . (telephone-line-evil-tag-segment))
          (accent . (my/tl-eldoc my/tl-buffer-info))
          (base   . (my/tl-remote-host my/tl-position
                                       my/tl-word-count my/tl-selection))))

  ;; ВАЖНО: каждая цветовая группа добавляет разделитель, даже если пустая
  ;; (см. `telephone-line-add-separators'), поэтому условные сегменты держим
  ;; в непустых группах (workspaces/time/major-mode всегда непустые).
  ;; Порядок как у doom-modeline: workspaces, дата, ... major-mode, process, vcs.
  (setq telephone-line-rhs
        '((misc   . (my/tl-workspaces))
          (time   . (my/tl-time))
          (accent . (telephone-line-major-mode-segment my/tl-process
                                                       telephone-line-vc-segment
                                                       my/tl-check my/tl-encoding
                                                       my/tl-lsp my/tl-mu4e
                                                       my/tl-github my/tl-compilation))))

  ;; ВАЖНО: `custom-set-faces!' не создаёт НОВЫЕ лица, только правит
  ;; существующие. Поэтому групповые лица объявляем через `defface'.
  (defface my/tl-misc-face
    '((t (:background "#6272a4" :foreground "#f8f8f2")))
    "Face for the telephone-line workspaces group.")
  (defface my/tl-time-face
    '((t (:background "#8be9fd" :foreground "#282a36" :weight bold)))
    "Face for the telephone-line date/time group.")

  ;; Группы: `base' — нейтральный фон, `misc' — воркспейсы, `time' — дата/время.
  (setq telephone-line-faces
        (append '((base . (mode-line . mode-line-inactive))
                  (misc . (my/tl-misc-face . mode-line-inactive))
                  (time . (my/tl-time-face . mode-line-inactive)))
                telephone-line-faces))

  ;; Заливка между левой и правой частями должна быть нейтральной (фон панели),
  ;; а не цветом первой правой группы. Переопределяем генератор с нейтральным
  ;; лицом `mode-line' для правого `telephone-line-fill'.
  (defun telephone-line--generate-mode-line ()
    `(,@(telephone-line--generate-mode-line-lhs)
      (:eval (when (or telephone-line-center-lhs telephone-line-center-rhs)
               (telephone-line-fill
                (/ (+ (window-width)
                      (telephone-line-width
                       ',(telephone-line--generate-mode-line-center)
                       ,(- (length telephone-line-rhs) 1)
                       ,telephone-line-primary-right-separator))
                   2)
                (telephone-line-face-map (caar telephone-line-center-lhs)))))
      ,@(telephone-line--generate-mode-line-center)
      (:eval (telephone-line-fill
              (telephone-line-width
               ',(telephone-line--generate-mode-line-rhs)
               ,(- (length telephone-line-rhs) 1)
               ,telephone-line-primary-right-separator)
              'mode-line))
      ,@(telephone-line--generate-mode-line-rhs)))

  ;; Внятная палитра под Dracula (тема задаёт сероватые telephone-line-*).
  (defun my/tl-apply-faces ()
    "Навесить цвета telephone-line под тему Dracula."
    (custom-set-faces!
      '(mode-line :background "#44475a" :foreground "#f8f8f2")
      '(mode-line-inactive :background "#282a36" :foreground "#6272a4")
      '(telephone-line-accent-active :background "#bd93f9" :foreground "#282a36" :weight bold)
      '(telephone-line-accent-inactive :background "#6272a4" :foreground "#282a36")
      '(telephone-line-evil-normal :background "#50fa7b" :foreground "#282a36" :weight bold)
      '(telephone-line-evil-insert :background "#8be9fd" :foreground "#282a36" :weight bold)
      '(telephone-line-evil-visual :background "#ffb86c" :foreground "#282a36" :weight bold)
      '(telephone-line-evil-replace :background "#ff5555" :foreground "#f8f8f2" :weight bold)
      '(telephone-line-evil-motion :background "#ff79c6" :foreground "#282a36" :weight bold)
      '(telephone-line-evil-operator :background "#f1fa8c" :foreground "#282a36" :weight bold)
      '(telephone-line-evil-emacs :background "#bd93f9" :foreground "#282a36" :weight bold)))
  (add-hook 'doom-load-theme-hook #'my/tl-apply-faces)
  (my/tl-apply-faces)

  ;; doom-modeline включал эти режимы в своём модуле — сохраняем поведение.
  (column-number-mode 1)
  (size-indication-mode 1)
  (telephone-line-mode 1))
