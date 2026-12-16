;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Appearance

;; Load custom theme.
(add-to-list 'custom-theme-load-path doom-user-dir)
(setq doom-theme 'desktop)
(defun my/transparent-terminal-background (&optional frame)
  (with-selected-frame (or frame (selected-frame))
    (unless (display-graphic-p)
      (dolist (face '(default fringe line-number line-number-current-line))
        (set-face-background face "unspecified-bg")))))
(add-hook 'doom-load-theme-hook #'my/transparent-terminal-background)
(add-hook 'after-make-frame-functions #'my/transparent-terminal-background)
;; Theme background opacity.
(add-to-list 'default-frame-alist '(alpha-background . @codeBackgroundOpacity@))
;; Set font.
(setq doom-font (font-spec :family "@codeFontName@" :size @codeFontSize@))
;; Using a different font messes with fill-column-indicator alignment.
(custom-set-faces! '(font-lock-comment-face :family "@codeFontName@" :size @codeFontSize@ :slant italic))
;; Line number colour.
(custom-set-faces!
  '(line-number :foreground "@colourLineNumber@")
  '(line-number-current-line :foreground "@colourLineNumberCurrent@")
  )
;; Relative line numbers.
(setq display-line-numbers-type 'relative)
;; Show popup without delay!
(setq which-key-idle-delay 0.05)
;; Always show character limit.
(global-display-fill-column-indicator-mode 1)
;; Always show tab bar.
(use-package! persp-mode-tab-bar :after persp-mode :config (persp-mode-tab-bar-mode 1))
;; Always show current files in project, no need to cache!
(after! projectile (setq projectile-enable-caching nil))

;; Skip Doom's quit confirmation.
(setq confirm-kill-emacs nil)

;; Mode line

(defun my/modeline-short-file-name (path)
  "Keep only the parent directory and file name in the displayed PATH."
  (substring path (or (string-match-p "[^/]+/[^/]+\\'" path) 0)))

(after! doom-modeline
  (setq doom-modeline-percent-position nil
        doom-modeline-vcs-max-length most-positive-fixnum)
  (advice-add #'doom-modeline-buffer-file-name :filter-return #'my/modeline-short-file-name)
  (defadvice! my/modeline-check-label-a (icon _unicode _text face)
    :override #'doom-modeline-check-icon
    (propertize
     (pcase icon
       ("nf-md-timer_sand" "Checking")
       ("nf-md-check_circle_outline" "OK")
       ("nf-md-alert_circle_outline" (if (eq face 'doom-modeline-urgent) "Errors" "Issues"))
       ("nf-md-alert_box_outline" (pcase face
                                    ('doom-modeline-debug "No checker")
                                    ('doom-modeline-warning "Disabled")
                                    (_ "Check failed")))
       ("nf-md-pause_circle_outline" "Paused")
       ("nf-md-file_question_outline" "Unknown")
       (_ "Issues"))
     'face face))
  (setq doom-modeline-check-icon nil)
  (defadvice! my/modeline-project-check-a (fn &rest args)
    :around #'doom-modeline-segment--check
    (if (and (bound-and-true-p lsp-mode) (lsp-workspaces))
        (let ((errors 0)
              (warnings 0)
              (infos 0))
          (maphash (lambda (_file diagnostics)
                     (dolist (diagnostic diagnostics)
                       (pcase (or (lsp:diagnostic-severity? diagnostic) 1)
                         (1 (cl-incf errors))
                         (2 (cl-incf warnings))
                         (_ (cl-incf infos)))))
                   (lsp-diagnostics t))
          (concat
           (doom-modeline-spc)
           (propertize
            (if (= (+ errors warnings infos) 0)
                "Project OK"
              (concat "Project "
                      (string-join
                       (delq nil
                             (list (when (> errors 0) (format "%d error%s" errors (if (= errors 1) "" "s")))
                                   (when (> warnings 0) (format "%d warning%s" warnings (if (= warnings 1) "" "s")))
                                   (when (> infos 0) (format "%d info" infos))))
                       ", ")))
            'face (cond ((> errors 0) 'doom-modeline-urgent)
                        ((> warnings 0) 'doom-modeline-warning)
                        (t 'doom-modeline-info)))
           (doom-modeline-spc)))
      (apply fn args)))
  (remove-hook 'doom-modeline-mode-hook #'size-indication-mode)
  (remove-hook 'doom-modeline-mode-hook #'column-number-mode)
  (size-indication-mode -1)
  (column-number-mode -1)
  (line-number-mode -1))

;; Doom's checker segment already displays diagnostic counts.
(setq lsp-modeline-diagnostics-enable nil)
(setq lsp-haskell-plugin-stan-global-on nil)

(after! lsp-ui
  (setq lsp-ui-doc-enable t
        lsp-ui-doc-max-height 16
        lsp-ui-doc-position 'top
        lsp-ui-doc-show-with-cursor t
        lsp-ui-doc-side 'right
        lsp-ui-sideline-diagnostic-max-lines 8))

(after! flycheck
  (setq-default flycheck-error-list-scope 'project))

;; Clipboard

;; Copy from terminal Emacs to the system clipboard.
(use-package! clipetty :demand t :config (global-clipetty-mode 1))

;; Navigation

(defun my/windmove-or-tmux (move direction)
  "Run MOVE, or select the tmux pane in DIRECTION at the edge."
  (condition-case err
      (funcall move)
    (user-error
     (unless (and (getenv "TMUX" (selected-frame)) (not (display-graphic-p)))
       (signal (car err) (cdr err)))
     ;; Avoid shell-command's output buffer, which can trigger a direnv LSP restart.
     (let ((status (call-process "tmux" nil nil nil "select-pane" direction)))
       (unless (equal status 0)
         (user-error "tmux select-pane %s failed: %s" direction status))))))

(map! "M-h" (cmd! (my/windmove-or-tmux #'windmove-left "-L"))
      "M-j" (cmd! (my/windmove-or-tmux #'windmove-down "-D"))
      "M-k" (cmd! (my/windmove-or-tmux #'windmove-up "-U"))
      "M-l" (cmd! (my/windmove-or-tmux #'windmove-right "-R"))
      "C-;" #'evil-window-vsplit
      "C-/" #'evil-window-split)

;; Org

(setq org-directory "~/org/")

;; vi keys for pane navigation.
(map!
   :leader
   :desc "Open global org file"
   "o g"
   (cmd! (find-file (expand-file-name "global.org" org-directory))))

;; QML

;; Automatically load qml-mode for .qml files
(add-to-list 'auto-mode-alist '("\\.qml\\'" . qml-mode))
;; Optional: If you use LSP and want to use the Qt Language Server (qmlls)
(add-hook 'qml-mode-hook #'lsp!)
