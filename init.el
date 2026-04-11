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
 '(package-selected-packages
   '(cape consult corfu corfu-terminal doom-modeline ef-themes
	  flymake-ruff gptel nerd-icons orderless org-bullets
	  pdf-tools pet vertico vterm)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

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
  (setq-default pdf-view-display-size 'fit-page)
  (setq pdf-view-resize-factor 1.1)
  ;; Disable incompatible modes in pdf-view-mode
  (add-hook 'pdf-view-mode-hook
            (lambda ()
              (display-line-numbers-mode -1)
              (hl-line-mode -1))))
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
  (org-mode . variable-pitch-mode)
  (org-mode . visual-line-mode)
  ;; Use variable-pitch font in org buffers (prose feels better)
  (org-mode . variable-pitch-mode)
  ;; Word wrap at window edge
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
  (setq gptel-model 'claude-sonnet-4-5)
  (setq gptel-default-system-prompt
        "You are a helpful assistant. Be concise and precise.")
  (setq gptel-org-branching-context t)
  ;; Use non-heading prefixes so they don't interfere with org tree structure
  (setf (alist-get 'org-mode gptel-prompt-prefix-alist) "@user\n")
  (setf (alist-get 'org-mode gptel-response-prefix-alist) "@assistant\n")
  ;; Set keybindings explicitly outside :bind
  ;; to avoid <return> parsing issues
 (global-set-key (kbd "C-c RET") 'gptel-send)
 (global-set-key (kbd "C-c C-<return>") 'gptel-menu)
 (add-hook 'org-mode-hook
          (lambda ()
            (local-set-key (kbd "C-c RET") 'gptel-send)
            (when (and buffer-file-name
                       (string-prefix-p
                        (expand-file-name "~/Documents/org/chats/")
                        buffer-file-name))
              (gptel-mode 1)))))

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
  (python-mode . eglot-ensure)
  (python-ts-mode . eglot-ensure)
  :config
  ;; Use pyright as the Python language server
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("pyright-langserver" "--stdio")))
  ;; Don't log LSP events — keeps things fast
  (setq eglot-events-buffer-size 0)
  ;; Shutdown server after killing last managed buffer
  (setq eglot-autoshutdown t)
  ;; Use ruff for formatting via eglot
  (add-hook 'python-mode-hook
          (lambda ()
            (add-hook 'before-save-hook 'eglot-format-buffer nil t))))

;; ruff — fast Python linter and formatter
(use-package flymake-ruff
  :hook (python-mode . flymake-ruff-load))
