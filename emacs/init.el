;;; --- init.el -------------------------- -*- lexical-binding: t; -*-


;; "Full mode" is activated a '.full' marker file in the Emacs
;; directory. Without it, only built-in packages are used.
;;
;; Full mode is opt-in for portability between machines, etc.
(defvar jp/full-mode
  (file-exists-p (expand-file-name ".full" user-emacs-directory))
  "Non-nil when full mode is enabled.")

;; Raising the garbage collection threshold while the minibuffer is
;; open can make the minibuffer more performant and less freeze-prone.
(add-hook 'minibuffer-setup-hook #'jp/gc-raise)
(add-hook 'minibuffer-exit-hook #'jp/gc-restore-deferred)

(defun jp/show-startup-stats ()
  "Show initialization duration in the minibuffer after startup."
  (message
   "Emacs started in %s seconds with %d GCs (%s mode)."
   (format "%.2f" (float-time
                   (time-subtract after-init-time before-init-time)))
   gcs-done
   (if jp/full-mode "full" "lite")))

;; Show total startup time once Emacs has finished loading.
(add-hook 'emacs-startup-hook #'jp/show-startup-stats)

(load custom-file :no-error-if-file-is-missing)


;;; --- Package management -------------------------------------------


(when jp/full-mode
  ;; Saves a lot of startup time.
  (setopt straight-check-for-modifications nil)

  ;; Use Straight for package management, mainly for performance.
  (defvar bootstrap-version)
  (let ((bootstrap-file
         (expand-file-name
          "straight/repos/straight.el/bootstrap.el"
          (or (bound-and-true-p straight-base-dir)
              user-emacs-directory)))
        (bootstrap-version 7))
    (unless (file-exists-p bootstrap-file)
      (with-current-buffer
          (url-retrieve-synchronously
           "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
           'silent 'inhibit-cookies)
        (goto-char (point-max))
        (eval-print-last-sexp)))
    (load bootstrap-file nil 'nomessage))

  ;; Hide excessive warnings, etc. related to native compilation.
  (add-to-list 'display-buffer-alist
               '("\\`\\*\\(Warnings\\|Compile-Log\\)\\*\\'"
                 (display-buffer-no-window)
                 (allow-no-window . t)))

  (straight-use-package 'use-package)
  (setopt straight-use-package-by-default t)
  (setopt straight-vc-git-default-clone-depth 1)

  ;; Always require packages specified below to be present.
  (require 'use-package-ensure)
  (setopt use-package-always-ensure t))


;;; --- Basic editing & options --------------------------------------


;; Do not create the annoying backfiles (tildes) or lockfiles (hash)
;; that Emacs likes to create by default.
(setopt make-backup-files nil
	create-lockfiles nil)

(setopt truncate-lines t)		; Don't wrap long lines.
(setopt ring-bell-function 'ignore)	; Disable flashing bell.

(setopt use-short-answers t)		; Allow 'y' instead of 'yes'.

;; Automatically reload files from disk on change.
(setopt auto-revert-avoid-polling t)
(setopt auto-revert-check-vc-info t)
(global-auto-revert-mode)

(setopt cursor-type 'bar)		; Use traditional bar cursor.
(global-hl-line-mode)			; Highlight cursor line.

(delete-selection-mode t)   ; Behave a little more like other editors.
(electric-pair-mode t)	    ; Auto-close parentheses, etc.
(column-number-mode t)	    ; Show column numbers in mode line.

(setq completion-ignore-case t)	    ; Use case-insensitive completion.

(defun jp/set-fill-length-70 ()
  "Set the current buffer's fill length to 70 columns."
  (setq fill-column 70))

;; Wrap text to 100 columns by default, but for historical reasons,
;; use 70 columns for Elisp.
(setopt fill-column 100)
(add-hook 'emacs-lisp-mode-hook #'jp/set-fill-length-70)

(global-display-fill-column-indicator-mode) ; Show fill column ruler.

(setopt sentence-end-double-space nil)	; It is no longer the 1900s.
(setopt show-trailing-whitespace t)	; Show trailing spaces.
(setopt require-final-newline t)	; End files with a newline.

;; Improve scrolling experience.
(setopt scroll-margin 6)
(setopt scroll-conservatively 8)
(setopt mouse-wheel-progressive-speed nil)

;; Improve scrolling performance.
(setopt fast-but-imprecise-scrolling t)	; Don't fontify mid-scroll.
(setopt auto-window-vscroll nil)	; Reduce  lag on tall lines.

;; Prevent the "ls does not support dired" message by not attempting
;; to use use the flag at all on Darwin.
(when (string= system-type "darwin")
  (setopt dired-use-ls-dired nil))

;; Don't make a million dired buffers.
(setq dired-kill-when-opening-new-dired-buffer t)

;; Hide permissions/owner by default in dired.
(add-hook 'dired-mode-hook #'dired-hide-details-mode)

;; Emacs has very strange defaults for indentation, and formatting
;; styles vary from project to project. It is best to mimic the
;; existing indentation style, which can be guessed from the buffer
;; using the 'dtrt-indent' package.
(use-package dtrt-indent
  :when jp/full-mode
  :hook ((c-mode
	  c++-mode
	  objc-mode
	  rust-mode
	  python-mode
	  js-mode
	  json-mode) . dtrt-indent-mode))

(defun jp/add-hl-todo-keywords ()
  ;; Don't set if the package isn't loaded yet.
  (when (boundp 'hl-todo-keyword-faces)
    (add-to-list 'hl-todo-keyword-faces '("NB" . warning))))

;; Highlight "TODO", etc. in comments.
(use-package hl-todo
  :hook (prog-mode . hl-todo-mode)
  :config (jp/add-hl-todo-keywords))

;; This affects the way braces are indented automatically; the default
;; is the GNU-style. Gross.
(setopt c-default-style "bsd")

;; This looks obtuse, but this configures `c-mode' to use C++-style
;; comments (//) and is seemingly the recommended way to do so.
(add-hook 'c-mode-hook
          (lambda ()
            (c-toggle-comment-style -1)))

;; Default Python doc comment wrapping style is also not aligned with
;; what most style guides and formatters advise nowadays.
(setopt python-fill-docstring-style 'pep-257-nn)


;;; --- User interface -----------------------------------------------


;; Enable mouse support in terminal mode.
(unless (display-graphic-p)
  (xterm-mouse-mode))

;; Allegedly saves rendering time.
(setopt cursor-in-non-selected-windows nil)
(setopt highlight-nonselected-windows nil)

;; Live help for long key combos; built-in since Emacs 30.
(use-package which-key
  :when (or jp/full-mode (>= emacs-major-version 30))
  :hook (after-init . which-key-mode))

;; Sublime-style multiple cursors.
(use-package multiple-cursors
  :when jp/full-mode
  ;; Adds a perceivable delay to startup time, but an imperceivable
  ;; delay when loaded on-demand; also used infrequently enough that
  ;; the on-demand delay is justified.
  :defer t
  :bind ("C-\\" . 'mc/mark-next-like-this)
  ;; Disable annoying prompt asking you if you would like to do the
  ;; exact thing you requested to do.
  :custom (mc/always-run-for-all t))

;; Modern & minimal text-completion popup.
(use-package corfu
  :when jp/full-mode
  :hook (prog-mode . corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-cycle t)
  (corfu-auto-prefix 2)
  (corfu-scroll-margin 2))

(defun jp/corfu-terminal ()
  (unless (display-graphic-p)
    (corfu-terminal-mode +1)))

;; Corfu support for terminal Emacs.
(use-package corfu-terminal
  :when (and jp/full-mode (< emacs-major-version 31))
  :after corfu
  :hook (corfu-mode . jp/corfu-terminal))

;; Better minibuffer completion.
(use-package vertico
  :when jp/full-mode
  :hook (after-init . vertico-mode))

;; Multiple & fuzzy completion style that works very well in
;; conjunction with Vertico.
(use-package orderless
  :when jp/full-mode
  :after vertico
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

(defun jp/macos-dark-mode-p ()
  "Is macOS currently in dark mode?"
  (with-temp-buffer
    (call-process "defaults" nil t nil "read" "-g" "AppleInterfaceStyle")
    (string-prefix-p "Dark" (buffer-string))))

(defun jp/load-theme ()
  (modus-themes-load-theme
   (if (and (string= system-type "darwin") (jp/macos-dark-mode-p))
       'modus-vivendi
     'modus-operandi)))

(use-package modus-themes
  :when jp/full-mode
  :commands modus-themes-load-theme
  :hook ((window-setup . jp/load-theme)
	 ;; Need to do this again here since Modus will clobber the
	 ;; keywords list, undoing our changes if we already updated
	 ;; the list via the hook after `hl-todo' was loaded.
	 ;;
	 ;; There exists a sequence of events such that we wind up
	 ;; adding our extra keywords twice, but that has seemed to
	 ;; not be an issue so far...
	 (modus-themes-after-load-theme . jp/add-hl-todo-keywords)))

(defun jp/macos-pbpaste ()
  "Get the contents of the macOS pasteboard."
  (shell-command-to-string "pbpaste"))

(defun jp/macos-pbcopy (text &optional push)
  "Set the contents of the macOS pasteboard."
  (let ((process-connection-type nil))
    (let ((proc (start-process "pbcopy" "*Messages*" "pbcopy")))
      (process-send-string proc text)
      (process-send-eof proc))))

;; When running in the terminal, we need to set these so copy/paste
;; syncs with the system clipboard properly.
(when (and (string= system-type "darwin") (not (display-graphic-p)))
  (setq interprogram-cut-function 'jp/macos-pbcopy
	interprogram-paste-function 'jp/macos-pbpaste))


;;; --- Extra language support ---------------------------------------


(use-package rust-mode
  :when jp/full-mode
  :mode (("\\.rs\\'" . rust-mode))
  ;; By default, this binding gets stolen by `rust-mode', which is
  ;; annoying. How else am I meant to wrap my comments?
  :bind (:map rust-mode-map ("M-q" . nil))
  ;; On that note, fill to the standard column for Rust.
  :hook (rust-mode . (lambda () (setq fill-column 100))))

(use-package elixir-mode
  :when jp/full-mode
  :mode (("\\.ex\\'" . elixir-mode)
	 ("\\.exs\\'" . elixir-mode)))

(use-package cmake-mode
  :when jp/full-mode
  :mode (("CMakeLists\\.txt\\'" . cmake-mode)
         ("\\.cmake\\'" . cmake-mode)))

(use-package yaml-mode
  :when jp/full-mode
  :mode (("\\.ya?ml\\'" . yaml-mode))
  :custom ((yaml-indent-offset 2)))

(use-package toml-mode
  :when jp/full-mode
  :mode "\\.toml\\'")

(use-package markdown-mode
  :when jp/full-mode
  :mode ("\\.md\\'" . gfm-mode))

(use-package typst-mode
  :when jp/full-mode
  :mode ("\\.typ\\'" . typst-mode))


;;; --- IDE-like features --------------------------------------------


;; Snippet engine; needed for auto-complete, etc.
(use-package yasnippet
  :when jp/full-mode
  :hook (prog-mode . yas-minor-mode)
  :bind ("M-i" . 'yas-insert-snippet))

;; The primary YASnippet package does not include any snippets, only
;; the functionality for using them. The default snippet collection is
;; shipped separately in this package.
(use-package yasnippet-snippets
  :when jp/full-mode
  :after yasnippet
  :config (yasnippet-snippets-initialize))

;; Tree-style expansion in dired.
(use-package dired-subtree
  :when jp/full-mode
  :after dired
  :bind (:map dired-mode-map
	      ;; XXX: `<tab>' doesn't work in terminal.
              ("TAB" . dired-subtree-toggle)
              ("<backtab>" . dired-subtree-cycle)))

;; Graphical, interactive Git interface.
(use-package magit
  :when jp/full-mode
  :commands magit-status
  :config
  ;; Allegedly improves performance by avoiding querying $PATH.
  (when (string= system-type "darwin")
    (setopt magit-git-executable "/opt/homebrew/bin/git"))
  :custom
  ;; Allegedly faster Git process throughput.
  (magit-process-connection-type nil)

  ;; Don't incessantly ask to save changes.
  (magit-save-repository-buffers nil)

  ;; Show word-level diffs.
  (magit-diff-refine-hunk (quote all))

  ;; Replace the current window when opening Magit, rather than
  ;; creating a new one.
  (magit-display-buffer-function
   'magit-display-buffer-same-window-except-diff-v1))

(setq vc-handled-backends '(Git))	; Performance? Can't remember.

(defun jp/project-try-nearest-git (dir)
  (let ((root (locate-dominating-file dir ".git")))
    (when root
      (require 'vc-git)
      (list 'vc 'Git (expand-file-name root)))))

;; Always prefer the nearest Git repo when attempting to find the
;; appropriate project direcotry. Prevents always going to the root
;; repo when working with lots of submodules.
(add-hook 'project-find-functions #'jp/project-try-nearest-git)

(defun jp/project-has-noeglot-p ()
  "Return non-nil if the current project has a '.noeglot' file at its root."
  (when-let ((project (project-current)))
    (file-exists-p (expand-file-name ".noeglot" (project-root project)))))

(defun jp/eglot-ensure-most-of-the-time ()
  "Activate Eglot, unless requested otherwise or if it would be bad."
  (unless (or (file-remote-p default-directory)
              (jp/project-has-noeglot-p))
    (eglot-ensure)))

;; Integration with language servers for completion.
(use-package eglot
  :when jp/full-mode
  :hook ((c-mode
	  c++-mode
	  objc-mode
	  python-mode
	  js-mode
	  rust-mode) . jp/eglot-ensure-most-of-the-time)
  :config
  (add-to-list 'eglot-server-programs '((python-mode) . ("ty" "server")))
  :custom
  ;; Allegedly improve performance by cutting down on modeline noise?
  (eglot-report-progress nil)
  ;; Reduce pointless GC pressure.
  (eglot-events-buffer-config '(:size 0 :format full))
  ;; Auto-shutdown when the last buffer using a server is closed.
  (eglot-autoshutdown t)
  ;; Don't block UI while connecting.
  (eglot-sync-connect nil)
  ;; Use more subtle highlighting.
  (eglot-highlight-symbol-face highlight)
  ;; Unsure what this is; it line height from jumping around.
  (eglot-code-action-indications '(eldoc-hint))
  ;; Don't want either of these anti-features.
  (eglot-ignored-server-capabilities '(:inlayHintProvider
				       :documentOnTypeFormattingProvider)))

;; New package in Emacs 31, supercedes the equivalent Eglot actions.
(use-package refactor
  :when jp/full-mode
  :bind (("C-; r" . refactor-rename)
	 ("C-; a" . refactor)))

;; Good integration with Ripgrep.
(use-package rg
  :when jp/full-mode
  :bind (("C-c s" . rg-menu))
  :custom (rg-show-header . nil))


;;; --- Org ----------------------------------------------------------


(defun jp/org-config-appearance ()
  "Disable line numbers and fill indicator in Org buffers."
  (display-fill-column-indicator-mode -1)
  (display-line-numbers-mode -1))

(defun jp/org-agenda ()
  "Open personal Org agenda view."
  (interactive)
  (org-agenda nil "A"))

(defun jp/org-capture-task ()
  "Capture a new task."
  (interactive)
  (org-capture nil "t"))

(use-package org
  :bind (("C-c a" . org-agenda)
	 ("C-c A" . jp/org-agenda)
	 ("C-c c" . org-capture)
	 ("C-c t" . jp/org-capture-task)
	 ("C-c l" . org-store-link))
  :hook ((org-mode . turn-on-auto-fill)
         ((org-mode org-agenda-mode) . jp/org-config-appearance))
  :custom
  (org-startup-indented t)
  (org-agenda-files '("~/Global.org"))
  (org-default-notes-file "~/Global.org")
  (org-agenda-window-setup 'only-window)

  (org-agenda-custom-commands
   '(("A" "Personal agenda"
      ((agenda "" ((org-agenda-overriding-header "Last week\n")
		   (org-agenda-span 'week)
		   (org-agenda-start-day "-7d")))
       (agenda "" ((org-agenda-overriding-header "This week\n")
		   (org-agenda-span 'week)
		   (org-agenda-start-day "+0d")))
       (agenda "" ((org-agenda-overriding-header "Next week\n")
		   (org-agenda-span 'week)
		   (org-agenda-start-day "+7d")))
       (todo nil ((org-agenda-overriding-header "Backlog\n")
		  (org-agenda-skip-function '(org-agenda-skip-entry-if 'scheduled)))))

      ((org-agenda-scheduled-leaders '("" ""))
       (org-agenda-remove-tags nil)
       (org-agenda-prefix-format "  ")
       (org-agenda-sorting-strategy '(time-up todo-state-down priority-down)))))))


;;; --- Extra keybindings --------------------------------------------


(defun jp/kill-other-buffers ()
  "Kill all buffers except the current and default ones."
  (interactive)
  (when (yes-or-no-p "Kill all other buffers? ")
    (let ((keep (list (current-buffer)
                      (get-buffer "*Messages*")
                      (get-buffer "*scratch*"))))
      (dolist (buf (buffer-list))
        (unless (memq buf keep)
          (kill-buffer buf))))))

(use-package emacs
  :bind (("C-x C-b" . switch-to-buffer)
	 ("C-x K"   . jp/kill-other-buffers)
	 ("C-c C-e" . eval-buffer)

	 ("C-c r" . replace-regexp)

	 ("C-c o" . overwrite-mode)

	 ("C-x C-p" . project-find-file)

	 ("C-=" . text-scale-increase)
	 ("C--" . text-scale-decrease)))


;;; ------------------------------------------------------------------


;; Bring the GC threshold down to normal levels now that all
;; initialization is complete.
(jp/gc-restore-deferred)
