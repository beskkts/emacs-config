;; init.el — Emacs configuration
;; Semicolons are comments in elisp

;; ─────────────────────────────────────────
;; PACKAGE MANAGEMENT
;; ─────────────────────────────────────────

;; Emacs has a built-in package manager. These are the main
;; repositories packages are downloaded from.
;; Disable package signature checking
;; GPG keyring issues are common on fresh installs
(setq package-check-signature nil)
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; 'use-package' is a macro that makes loading and configuring
;; packages clean and declarative. It's built into Emacs 29+.
;; This ensures it's available.
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))
(require 'use-package)

;; Always download packages if not already installed.
;; This means your init.el is self-bootstrapping on a new machine.
(setq use-package-always-ensure t)


;; ─────────────────────────────────────────
;; BASIC BEHAVIOUR
;; ─────────────────────────────────────────

;; Disable the startup splash screen
(setq inhibit-startup-message t)

;; Start with a blank *scratch* buffer — no default explanatory text
(setq initial-scratch-message nil)

;; Disable the menu bar (you can re-enable if you prefer)
;; (menu-bar-mode -1)

;; Disable the toolbar (the icon bar)
(tool-bar-mode -1)

;; Show line numbers in every buffer
(global-display-line-numbers-mode t)

;; Highlight the current line — makes it easier to track your cursor
;;(global-hl-line-mode t)

;; When you type with a region selected, replace it (like every other editor)
(delete-selection-mode t)

;; Remember where your cursor was when you last visited a file
(save-place-mode t)

;; Show matching parentheses — invaluable for elisp later
(show-paren-mode t)

;; ─────────────────────────────────────────
;; IBUFFER
;; ─────────────────────────────────────────

;; Replace the default C-x C-b buffer list with ibuffer
(global-set-key (kbd "C-x C-b") 'ibuffer)

;; Auto-refresh ibuffer when buffers change
(add-hook 'ibuffer-mode-hook #'ibuffer-auto-mode)

;; Group buffers by their major mode or project
(setq ibuffer-saved-filter-groups
      '(("default"
         ("Org"     (mode . org-mode))
         ("Dired"   (mode . dired-mode))
         ("Emacs"   (or (name . "^\\*scratch\\*$")
                        (name . "^\\*Messages\\*$")
                        (name . "^\\*Warnings\\*$")))
         ("Help"    (or (name . "^\\*Help\\*$")
                        (name . "^\\*info\\*$"))))))

(add-hook 'ibuffer-mode-hook
          (lambda ()
            (ibuffer-switch-to-saved-filter-groups "default")))

;; ─────────────────────────────────────────
;; COMPLETION: Vertico + Orderless + Consult
;; ─────────────────────────────────────────

;; Vertico: vertical minibuffer completion UI
(use-package vertico
  :init
  (vertico-mode))

;; Orderless: fuzzy/multi-term matching style
;; e.g. typing "org conf" will match "~/.emacs.d/init-org-config.el"
(use-package orderless
  :init
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

;; Persist minibuffer history across sessions
;; Vertico uses this to sort by most recently used
(use-package savehist
  :init
  (savehist-mode))

;; Consult: search and navigation commands
(use-package consult
  :config
  (setq consult-find-command "fd --color=never --full-path ARG OPTS")
  :bind
  ("C-x b"   . consult-buffer)
  ("C-x C-r" . consult-recent-file)
  ("M-y"     . consult-yank-pop)
  ("M-g g"   . consult-goto-line)
  ("C-s"     . consult-line)
  ("C-c f"   . consult-find)
  ("C-c s" . consult-line-multi)
  ("C-c g"   . consult-ripgrep))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

(recentf-mode 1)

(setq recentf-max-saved-items 200)   ;; how many files to remember
(setq recentf-auto-cleanup 'never)   ;; disable automatic cleanup (can be slow)

;; Optional: exclude some noisy files
(setq recentf-exclude
      '("/tmp/"
        "/ssh:"
        "\\.cache"
        "\\.git/"))
;; ─────────────────────────────────────────
;; DIRED
;; ─────────────────────────────────────────

;; 'a' opens a file/dir without creating a new Dired buffer
;; keeps things tidy
(put 'dired-find-alternate-file 'disabled nil)

;; Show human-readable file sizes (KB, MB etc)
(setq dired-listing-switches "-alh")

;; Use GNU ls (from coreutils) instead of macOS BSD ls
;; Required for Dired to work properly on macOS
(when (eq system-type 'darwin)
  (setq insert-directory-program "/opt/homebrew/bin/gls")
  (setq dired-listing-switches "-alh --group-directories-first"))

;; ─────────────────────────────────────────
;; TERMINAL: vterm
;; ─────────────────────────────────────────

(use-package vterm
  :commands vterm
  :config
  (setq vterm-max-scrollback 10000)  ; remember 10k lines of history
  (setq vterm-shell "/bin/zsh"))     ; use zsh explicitly
;; Quick launch keybinding for vterm
(global-set-key (kbd "C-c t") 'vterm)

;; ─────────────────────────────────────────
;; PDF SUPPORT
;; ─────────────────────────────────────────

(use-package pdf-tools
  :magic ("%PDF" . pdf-view-mode)
  :config
  (pdf-tools-install :no-query)
  (setq-default pdf-view-display-size 'fit-width)
  (setq pdf-view-resize-factor 1.1)
;;  Disable incompatible modes in pdf-view-mode
  (add-hook 'pdf-view-mode-hook
            (lambda ()
              (display-line-numbers-mode -1)
              (hl-line-mode -1))))

;; (use-package openwith
;;   :config
;;   (setq openwith-associations
;;         '(("\\.pdf\\'" "open" (file))))
;;   (openwith-mode 1))

(use-package pdf-view-restore
  :after pdf-tools
  :config
  (add-hook 'pdf-view-mode-hook 'pdf-view-restore-mode)
  ;; Where to store the position data
  (setq pdf-view-restore-filename
        (expand-file-name ".pdf-view-restore" user-emacs-directory)))

(add-hook 'pdf-view-mode-hook
          (lambda ()
            (local-set-key (kbd "C-s") #'isearch-forward)))

;; Keep your existing pdf-tools config as-is, then add:

;; Generic "open externally" function
(defun my/open-file-externally ()
  "Open the current file (or Dired file at point) in the system viewer."
  (interactive)
  (let ((file (cond
               ;; In Dired: get the file under the cursor
               ((derived-mode-p 'dired-mode)
                (dired-get-file-for-visit))
               ;; In a regular buffer: get the file it's visiting
               (buffer-file-name buffer-file-name)
               (t (user-error "No file associated with this buffer")))))
    (cond
     ((eq system-type 'darwin)
      (start-process "open-external" nil "open" file))
     ((eq system-type 'gnu/linux)
      (start-process "open-external" nil "xdg-open" file))
     (t (user-error "Unsupported system type")))))

;; Bind it — C-c o for "open"
(global-set-key (kbd "C-c o") #'my/open-file-externally)

;; ─────────────────────────────────────────
;; FONT
;; ─────────────────────────────────────────

(set-face-attribute 'default nil
                    :font "Iosevka"
                    :height 160)

(set-face-attribute 'variable-pitch nil
                    :font "Georgia"
                    :height 160)
;; ─────────────────────────────────────────
;; AESTHETICS
;; ─────────────────────────────────────────

;; Nerd icons — required by doom-modeline
;; After installing, run: M-x nerd-icons-install-fonts
(use-package nerd-icons)

;; modus-operandi-tinted is built into Emacs — no package needed
;; ef-themes gives you more colourful light options to compare
(use-package ef-themes)

;; Load your theme — try these alternatives:
;;   modus-operandi          (crisp white)
;;   modus-operandi-tinted   (warm cream — recommended)
;;   ef-light                (clean, colourful)
;;   ef-spring               (soft greens and pastels)
;;   ef-day                  (warm yellows and blues)
(load-theme 'modus-operandi-tinted t)

;; Doom modeline
(use-package doom-modeline
  :init
  (doom-modeline-mode 1)
  :config
  (setq doom-modeline-height 35
        doom-modeline-bar-width 4
        doom-modeline-icon t
        doom-modeline-buffer-file-name-style 'truncate-upto-project))

;; ─────────────────────────────────────────
;; ORG-MODE
;; ─────────────────────────────────────────

(use-package org
  :bind
  ("C-c a" . org-agenda)
  ("C-c c" . org-capture)    ; worth adding now — we'll use this later
  :hook
  ;; ★ CHANGED: these two hooks were listed twice — harmless, but noise.
  ;; variable-pitch = proportional font for prose; visual-line = soft wrap.
  (org-mode . variable-pitch-mode)
  (org-mode . visual-line-mode)
  :config
  ;; Where your org files live — create this directory
  (setq org-directory "~/Documents/org")

  ;; Files the agenda searches for TODOs and schedules
  (setq org-agenda-files '("~/Documents/org"))

  ;; Custom TODO states — the text after | are DONE states
  (setq org-todo-keywords
        '((sequence "TODO" "IN-PROGRESS" "WAITING" "|" "DONE" "CANCELLED")))

  ;; Log a timestamp when you mark something DONE
  (setq org-log-done 'time)

  ;; Indent content under headings visually
  (setq org-startup-indented t)

  ;; Start files with all headings collapsed
  (setq org-startup-folded t)

  ;; Allow heading links to work across files
  (setq org-id-link-to-org-use-id t)
  ;; Capture templates
  (setq org-capture-templates
        '(("t" "Todo" entry
           (file+headline "~/Documents/org/inbox.org" "Tasks")
           "* TODO %?\n  %U\n")

          ("n" "Note" entry
           (file+headline "~/Documents/org/inbox.org" "Notes")
           "* %?\n  %U\n")

          ("c" "Chat" entry
           (file+datetree "~/Documents/org/chats.org")
           "* %?\n  %U\n"))))

;; Better looking bullets (optional but nice with light themes)
(use-package org-bullets
  :hook (org-mode . org-bullets-mode))

;; ─────────────────────────────────────────
;; MARKDOWN
;; ─────────────────────────────────────────

;; Added 20 Dec 2026 at Ranga's request: Markdown is his format for
;; logs and notes (org-mode is not being used). markdown-mode is not
;; built into Emacs (<=30), so this is the package that makes .md
;; files highlight, fold and edit properly. gfm-mode (GitHub
;; flavoured) is used for README.md files; gfm-mode is derived from
;; markdown-mode, so the markdown-mode hooks below apply to it too.
(use-package markdown-mode
  :mode (("README\\.md\\'" . gfm-mode)
         ("\\.md\\'" . markdown-mode)
         ("\\.markdown\\'" . markdown-mode))
  :hook
  ;; Same prose treatment as org-mode in this file:
  ;; proportional font + soft wrap.
  (markdown-mode . variable-pitch-mode)
  (markdown-mode . visual-line-mode)
  :config
  ;; Bigger headings, like org's look
  (setq markdown-header-scaling t)
  ;; Highlight fenced code blocks in their own language
  (setq markdown-fontify-code-blocks-natively t)
  ;; Use pandoc for export/preview (C-c C-c e / C-c C-c p / C-c C-c l)
  ;; only if it is actually installed — otherwise markdown-mode's
  ;; export would error out. Install with: brew install pandoc
  (when (executable-find "pandoc")
    (setq markdown-command "pandoc")))

;; ─────────────────────────────────────────
;; GPTEL — LLM chat interface
;; ─────────────────────────────────────────

(use-package gptel
  :config
  (setq gptel-backend
        (gptel-make-anthropic "Claude"
          :stream t
          :key (lambda ()
                 (auth-source-pick-first-password
                  :host "api.anthropic.com"
                  :user "apikey"))))
  ;; ★ CHANGED: bumped model a generation (claude-sonnet-4-5 still works).
  (setq gptel-model 'claude-sonnet-4-6)
  ;; ★ CHANGED: `gptel-default-system-prompt' is not a real gptel variable —
  ;; the old line silently did nothing. The system prompt actually lives in
  ;; `gptel-directives' under the `default' key:
  (setf (alist-get 'default gptel-directives)
        "You are a helpful assistant. Be concise and precise.")
  (setq gptel-org-branching-context t)
  ;; Use non-heading prefixes so they don't interfere with org tree structure
  (setf (alist-get 'org-mode gptel-prompt-prefix-alist) "@user\n")
  (setf (alist-get 'org-mode gptel-response-prefix-alist) "@assistant\n"))


;; Create prefix
(define-prefix-command 'my/gptel-map)
(global-set-key (kbd "C-c l") 'my/gptel-map)

;; Core commands
(define-key my/gptel-map (kbd "s") #'gptel-send)     ;; send region/buffer
(define-key my/gptel-map (kbd "b") #'gptel)          ;; open chat buffer

;; Quick prompt helpers
(defun my/gptel--region-or-buffer ()
  (if (use-region-p)
      (buffer-substring-no-properties (region-beginning) (region-end))
    (buffer-substring-no-properties (point-min) (point-max))))

(defun my/gptel-explain (beg end)
  (interactive "r")
  (gptel-request
   (format "Explain this code clearly and concisely:\n\n%s"
           (buffer-substring-no-properties beg end))))

(defun my/gptel-review (beg end)
  (interactive "r")
  (gptel-request
   (format "Review this code. Point out bugs, inefficiencies, and improvements:\n\n%s"
           (buffer-substring-no-properties beg end))))

(defun my/gptel-refactor (beg end)
  (interactive "r")
  (gptel-request
   (format "Refactor this code for clarity and performance. Return only code:\n\n%s"
           (buffer-substring-no-properties beg end))))

(defun my/gptel-doc (beg end)
  (interactive "r")
  (gptel-request
   (format "Write clear documentation/comments for this code:\n\n%s"
           (buffer-substring-no-properties beg end))))

;; Bind helpers
(define-key my/gptel-map (kbd "e") #'my/gptel-explain)
(define-key my/gptel-map (kbd "r") #'my/gptel-review)
(define-key my/gptel-map (kbd "f") #'my/gptel-refactor)
(define-key my/gptel-map (kbd "d") #'my/gptel-doc)

;; Optional: replace region with response (very useful)
;; ★ CHANGED: the old version stored plain buffer positions, then deleted
;; that region whenever the (asynchronous) response arrived. If you had
;; typed anything earlier in the buffer while waiting, it deleted the wrong
;; text. Markers move with edits, so this version is safe.
(defun my/gptel-replace (beg end prompt)
  (interactive "r\nsPrompt: ")
  (let ((text (buffer-substring-no-properties beg end))
        (mbeg (copy-marker beg))
        (mend (copy-marker end)))
    (gptel-request
     (format "%s\n\n%s" prompt text)
     :callback
     (lambda (response _info)
       (when (stringp response)
         (with-current-buffer (marker-buffer mbeg)
           (save-excursion
             (goto-char mbeg)
             (delete-region mbeg mend)
             (insert response)))
         (set-marker mbeg nil)
         (set-marker mend nil))))))

(define-key my/gptel-map (kbd "x") #'my/gptel-replace)

;;; Resulting keys:
;; C-c l s → send
;; C-c l b → chat buffer
;; C-c l e → explain
;; C-c l r → review
;; C-c l f → refactor
;; C-c l d → document
;; C-c l x → replace region with custom prompt
 ;; (add-hook 'org-mode-hook
 ;;          (lambda ()
 ;;            (local-set-key (kbd "C-c RET") 'gptel-send)
 ;;            (when (and buffer-file-name
 ;;                       (string-prefix-p
 ;;                        (expand-file-name "~/Documents/org/chats/")
 ;;                        buffer-file-name))
 ;;              (gptel-mode 1)))))

;; ─────────────────────────────────────────
;; PYTHON DEVELOPMENT
;; ─────────────────────────────────────────

;; pet — automatically detects the correct Python interpreter
;; and virtual environment for each project
(use-package pet
  :config
  (add-hook 'python-base-mode-hook 'pet-mode -10))

;; corfu — in-buffer completion popup
(use-package corfu
  :init
  (global-corfu-mode)
  :config
  (setq corfu-auto t                 ; show completions automatically
        corfu-auto-delay 0.2         ; wait 0.2s before showing popup
        corfu-auto-prefix 2          ; start completing after 2 characters
        corfu-cycle t                ; cycle through candidates
        corfu-preselect 'prompt      ; don't auto-select first candidate
        corfu-quit-no-match t))      ; hide popup if no matches

;; corfu in terminal (vterm etc)
(use-package corfu-terminal
  :after corfu
  :config
  (unless (display-graphic-p)
    (corfu-terminal-mode +1)))

;; cape — adds extra completion sources to corfu
;; file paths, elisp symbols, dictionary words etc
(use-package cape
  :init
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev))

;; eglot — built-in LSP client
(use-package eglot
  :hook
  ;; python-base-mode covers BOTH python-mode and python-ts-mode.
  ;; ★ CHANGED: Emacs 30 opens .py files in python-ts-mode (tree-sitter)
  ;; when the grammar is installed, so hooking only python-mode meant
  ;; half this config never fired.
  (python-base-mode . eglot-ensure)
  :config
  ;; Use pyright as the Python language server
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("pyright-langserver" "--stdio")))
  ;; ★ CHANGED: eglot-events-buffer-size is obsolete in Emacs 30
  (setq eglot-events-buffer-config '(:size 0 :format full))
  ;; Shutdown server after killing last managed buffer
  (setq eglot-autoshutdown t))
  ;; ★ CHANGED: removed the before-save eglot-format-buffer hook.
  ;; pyright has NO formatter — that hook errored on every save.
  ;; Formatting is now handled by apheleia + ruff below.

;; ★ CHANGED (new): apheleia runs `ruff format` (+ import sorting) on save.
(use-package apheleia
  :hook (python-base-mode . apheleia-mode)
  :config
  (setf (alist-get 'python-mode apheleia-mode-alist) '(ruff-isort ruff))
  (setf (alist-get 'python-ts-mode apheleia-mode-alist) '(ruff-isort ruff)))

;; ruff — fast Python linter
;; ★ CHANGED: eglot takes over diagnostics in buffers it manages, which
;; silently disabled flymake-ruff. Loading it from eglot-managed-mode-hook
;; (the documented fix) makes ruff lint warnings appear alongside pyright's.
(use-package flymake-ruff
  :hook (eglot-managed-mode . flymake-ruff-load))

;; setting tab indents

(setq-default indent-tabs-mode nil)

;; ★ CHANGED: python-base-mode-hook so this also applies in python-ts-mode
(add-hook 'python-base-mode-hook
  (lambda ()
    (setq python-indent-offset 4)))
;; ─────────────────────────────────────────
;; SPELL CHECKING
;; ─────────────────────────────────────────

;; Use aspell as the spell checker backend
(setq ispell-program-name "aspell")
(setq ispell-extra-args '("--sug-mode=ultra" "--lang=en_GB"))

;; Enable flyspell in org-mode and text modes automatically
(add-hook 'org-mode-hook 'flyspell-mode)
(add-hook 'text-mode-hook 'flyspell-mode)

;; Enable flyspell for comments and strings in code
;; ★ CHANGED: python-base-mode-hook, same reason as above
(add-hook 'python-base-mode-hook 'flyspell-prog-mode)
