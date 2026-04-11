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
  ("C-c g"   . consult-ripgrep))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(consult doom-modeline ef-themes nerd-icons orderless pdf-tools
	     vertico vterm)))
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
