;;; personal-settings.el --- My emacs settings -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(require 'os-detection)

;; Change the way an Emacs frame is drawn upon startup depending on OS.
(cond
 ;; On Windows GUI, make Emacs a maximized window
 ((equal system-type 'windows-nt)
  (progn
    (add-hook 'emacs-startup-hook 'toggle-frame-maximized)
    (add-to-list 'default-frame-alist '(fullscreen . fullboth))))
 ;; On Guix, I use StumpWM, use a maximized frame to NOT cover Stump's modeline
 ((onghaik/is-guix-system)
  (progn
    (add-hook 'emacs-startup-hook 'toggle-frame-maximized)
    (add-to-list 'default-frame-alist '(maximized . fullboth))))
 ;; Otherwise, on GNU/Linux/BSD/OSX, make Emacs fullscreen
 ((equal system-type 'gnu/linux)
  (progn
    (add-hook 'emacs-startup-hook 'toggle-frame-fullscreen)
    (add-to-list 'default-frame-alist '(fullscreen . fullboth)))))

;; Set initial frame's width slighly larger than 80 characters wide.
(add-to-list 'default-frame-alist '(width . 90))

(setq
 ;; The initial buffer is created during startup even in non-interactive
 ;; sessions, and its major mode is fully initialized. Modes like `text-mode',
 ;; `org-mode', or even the default `lisp-interaction-mode' load extra packages
 ;; and run hooks, which can slow down startup.
 ;;
 ;; Using `fundamental-mode' for the initial buffer to avoid unnecessary
 ;; startup overhead.
 initial-major-mode 'fundamental-mode
 initial-scratch-message nil

 ;; Set-language-environment sets default-input-method, which is unwanted.
 default-input-method nil

 ;; Ask the user whether to terminate asynchronous compilations on exit.
 ;; This prevents native compilation from leaving temporary files in /tmp.
 native-comp-async-query-on-exit t

 ;; Allow for shorter responses: "y" for yes and "n" for no.
 read-answer-short t
 revert-buffer-quick-short-answers t)

;; Allow for shorter responses: "y" for yes and "n" for no.
(if (boundp 'use-short-answers)
    (setq use-short-answers t)
  (advice-add 'yes-or-no-p :override #'y-or-n-p))

;;;;;;;;;;;;;;;;
;; package.el ;;
;;;;;;;;;;;;;;;;

(unless (or (onghaik/is-guix-system)
	    (executable-find "guix"))
  (when (and (bound-and-true-p onghaik/package-initialize-and-refresh)
             (not (bound-and-true-p byte-compile-current-file)))
    (onghaik/package-initialize)))

(setq undo-limit (* 13 160000)
      undo-strong-limit (* 13 240000)
      undo-outer-limit (* 13 24000000)

      whitespace-line-column nil  ; Use the value of `fill-column'.

      ;; Disable ellipsis when printing s-expressions in the message buffer
      eval-expression-print-length nil
      eval-expression-print-level nil

      ;; This directs gpg-agent to use the minibuffer for passphrase entry
      epg-pinentry-mode 'loopback

      ;; By default, Emacs stores sensitive authinfo credentials as unencrypted
      ;; text in your home directory. Use GPG to encrypt the authinfo file for
      ;; enhanced security.
      auth-sources '("~/.authinfo.gpg")

      ;; Speed up 'find-library' and reduce completion clutter by excluding
      ;; internal helper files. This provides a library-focused list.
      find-library-include-other-files nil

      ;; Disable evaluation of `eval' forms in file-local variables. This
      ;; reduces the risk of executing untrusted code when opening files.
      enable-local-eval nil)

;;  `prettify-symbols-mode': Show unprettified symbol at point
(setq prettify-symbols-unprettify-at-point 'right-edge)

;;;;;;;;;;;
;; Files ;;
;;;;;;;;;;;

(setq
 ;; Delete by moving to trash in interactive mode
 delete-by-moving-to-trash (not noninteractive)
 remote-file-name-inhibit-delete-by-moving-to-trash t

 ;; Ignoring this is acceptable since it will redirect to the buffer regardless.
 find-file-suppress-same-file-warnings t

 ;; Automatically resolve symlinks to their true paths. This sets the correct
 ;; working directory so C-x C-f opens in the right folder and version control
 ;; tools recognize the Git repository.
 find-file-visit-truename t

 ;; Automatically follow a symlink to its source if that source is managed
 ;; by a version control system, rather than asking for permission.
 vc-follow-symlinks t

 ;; Prefer vertical splits over horizontal ones
 split-width-threshold 170
 split-height-threshold nil

 ;; Increase threshold for large-file warning to reduce prompts when opening
 ;; moderately large files while still preserving safeguards for large files.
 large-file-warning-threshold (* 100 1024 1024)) ; 100 Mb

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; comint (general command interpreter in a window) ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setq ansi-color-for-comint-mode t ; Renders native ANSI colors in the shell
      comint-prompt-read-only t
      comint-buffer-maximum-size 4096
      ;; Move the cursor to the bottom when the process prints new output
      comint-move-point-for-output t
      ;; Scroll the window viewport down when new output arrives
      comint-scroll-to-bottom-on-output t
      ;; Snap the view back down to the prompt the moment you start typing
      comint-scroll-to-bottom-on-input t)

;;;;;;;;;;;;;;;;;
;; Compilation ;;
;;;;;;;;;;;;;;;;;

(setq compilation-ask-about-save nil
      compilation-always-kill t
      ;; Parse up to 2048 characters per line in compilation buffers. This
      ;; safely catches deep errors and long paths without risking hangs.
      compilation-max-output-line-length 2048
      compilation-scroll-output 'first-error

      ;; Skip confirmation prompts when creating a new file or buffer
      confirm-nonexistent-file-or-buffer nil)

;; Add the ANSI color filter to the compilation filter hook to apply colors
;; immediately during compilation output processing.
(add-hook 'compilation-filter-hook 'ansi-color-compilation-filter)

;;;;;;;;;;;;;;;;;;
;; Backup files ;;
;;;;;;;;;;;;;;;;;;

(setq
 ;; Disable the creation of lockfiles (e.g., .#filename).
 ;; Modern workflows rely on `global-auto-revert-mode' to handle external file
 ;; changes gracefully, making the restrictive nature of lockfiles unnecessary.
 create-lockfiles nil

 ;; Disable backup files (e.g., filename~). Note that `auto-save-default'
 ;; remains enabled by default. Even with `make-backup-files' backups disabled,
 ;; Emacs will still generate temporary recovery files (e.g., #filename#) for
 ;; unsaved buffers. This protects your active work from sudden crashes while
 ;; ensuring the file system is cleaned up immediately upon a successful save.
 make-backup-files nil

 backup-directory-alist `(("." . ,(expand-file-name "backup" user-emacs-directory)))
 tramp-backup-directory-alist backup-directory-alist
 backup-by-copying-when-linked t
 backup-by-copying t  ; Backup by copying rather renaming
 delete-old-versions t  ; Delete excess backup versions silently
 version-control t  ; Use version numbers for backup files
 kept-new-versions 5
 kept-old-versions 5)

;;;;;;;;
;; VC ;;
;;;;;;;;

(setq vc-git-print-log-follow t
      ;; Remove obsolete version control systems to enhance file loading
      ;; performance, especially over TRAMP:
      ;;   - SCCS: A historical version control system.
      ;;   - SRC: A niche system with limited adoption.
      ;;   - Bzr: Obsolete. Even Canonical migrated to Git.
      ;;   - CVS: Largely superseded by newer version control systems.
      ;; Exception:
      ;;   - RCS: Obsolete, but still used by some sysadmins to version
      ;;     individual files, including files under /etc.
      vc-handled-backends '(Git SVN Hg RCS)
      vc-git-diff-switches '("--histogram"))  ; Faster algorithm for diffing.

;;;;;;;;;;;;;;;
;; Auto save ;;
;;;;;;;;;;;;;;;

;; Enable auto-save to safeguard against crashes or data loss. The
;; `recover-file' or `recover-session' functions can be used to restore
;; auto-saved data.
(setq auto-save-no-message t)

(when noninteractive
  ;; The command line interface
  (setq enable-dir-local-variables nil)
  (setq-default case-fold-search nil))

(setq
 ;; Do not auto-disable auto-save after deleting large chunks of text.
 auto-save-include-big-deletions t
 auto-save-list-file-prefix (expand-file-name "autosave/" user-emacs-directory)
 tramp-auto-save-directory (expand-file-name "tramp-autosave/" user-emacs-directory))

(defun onghaik/setup-auto-save-transforms ()
  "Configure `auto-save-file-name-transforms' for local and remote files.
This should be called after changing `auto-save-list-file-prefix'."
  (setq auto-save-file-name-transforms
        `(("\\`/[^/]*:\\([^/]*/\\)*\\([^/]*\\)\\'"
           ;; Redirect TRAMP (remote) file auto-saves to the local machine
           ;; (prefixed with "tramp-") to prevent Emacs from hanging due to
           ;; network latency during auto-save operations.
           ,(file-name-concat auto-save-list-file-prefix "tramp-\\2-") sha1)
          ("\\`/\\([^/]+/\\)*\\([^/]+\\)\\'"
           ;; Redirect absolute file paths auto-saves to the
           ;; `auto-save-list-file-prefix' directory. This appends the base
           ;; filename to the prefix, avoiding #file.txt# files across the
           ;; system.
           ,(file-name-concat auto-save-list-file-prefix "\\2-") sha1)))

  (when (memq system-type '(windows-nt cygwin ms-dos))
    (push `("\\`\\(/\\|[a-zA-Z]:/\\|//\\)\\([^/]+/\\)*\\([^/]+\\)\\'"
            ,(file-name-concat auto-save-list-file-prefix "\\3-") sha1)
          auto-save-file-name-transforms)))

(onghaik/setup-auto-save-transforms)

;; Ensure the directory for auto-save session logs exists with restricted
;; permissions.
(when auto-save-default
  (let ((auto-save-dir (file-name-directory auto-save-list-file-prefix)))
    (unless (file-directory-p auto-save-dir)
      (with-file-modes #o700
        (make-directory auto-save-dir t)))))

(setq kill-buffer-delete-auto-save-files t

      ;; Remove duplicates from the kill ring to reduce clutter
      kill-do-not-save-duplicates t

      ;; Preserve the system clipboard before Emacs delete/kill operations. By
      ;; default, deleting text in Emacs overwrites your system clipboard. For
      ;; example, if you copy a link from a browser, switch to Emacs, and delete
      ;; some text, your copied link is lost. This setting fixes that by pushing
      ;; the clipboard contents into your paste history right before the
      ;; deletion, ensuring external data remains retrievable via `yank-pop'.
      save-interprogram-paste-before-kill t)

;;;;;;;;;;;;;;;;;
;; Auto revert ;;
;;;;;;;;;;;;;;;;;

;; Auto-revert in Emacs is a feature that automatically updates the contents of
;; a buffer to reflect changes made to the underlying file.

;; Revert other buffers (e.g, Dired)
(setq global-auto-revert-non-file-buffers t
      global-auto-revert-ignore-modes '(Buffer-menu-mode))  ; Resolve issue #29

;; `recentf' maintains a list of recently accessed files.
(setq recentf-max-saved-items 210
      recentf-max-menu-items 15)

;; Enables Emacs to remember the last location within a file upon reopening.
(setq save-place-file (expand-file-name "saveplace" user-emacs-directory))

;; `savehist-mode' is an Emacs feature that preserves the minibuffer history
;; between sessions.
(setq history-length 300
      savehist-additional-variables
      '(register-alist                    ; macros
        mark-ring global-mark-ring        ; marks
        search-ring regexp-search-ring))  ; searches

;;;;;;;;;;;;;;;;;;;;;;;;
;; Frames and windows ;;
;;;;;;;;;;;;;;;;;;;;;;;;

(setq resize-mini-windows 'grow-only
      max-mini-window-height 0.33

      ;; The native border "uses" a pixel of the fringe on the rightmost
      ;; splits, whereas `window-divider-mode' does not.
      window-divider-default-bottom-width 1
      window-divider-default-places t
      window-divider-default-right-width 1)

;;;;;;;;;;;;;;
;; Filetype ;;
;;;;;;;;;;;;;;

(setq
 ;; Do not notify the user each time Python tries to guess the indent offset
 python-indent-guess-indent-offset-verbose nil
 sh-indent-after-continuation 'always)

;; Dired and ls-lisp
(require 'dired-config)

;; Ediff
(require 'ediff-config)

;; Diff
(require 'diff-config)

;;;;;;;;;;
;; Help ;;
;;;;;;;;;;

(setq
 ;; Enhance `apropos' and related functions to perform more extensive searches
 apropos-do-all t

 ;; Fixes #11: Prevents help command completion from triggering autoload.
 ;; Loading additional files for completion can slow down help commands and may
 ;; unintentionally execute initialization code from some libraries.
 help-enable-completion-autoload nil
 help-enable-autoload nil
 help-enable-symbol-autoload nil
 help-clean-buttons t
 help-window-select t)  ;; Focus new help windows when opened

;;; Eglot

(setq eglot-report-progress init-file-debug ; Prevent minibuffer spam
      eglot-autoshutdown t ; Shut down after killing last managed buffer

      ;; A setting of 0 means Eglot will not block the UI at all, allowing Emacs
      ;; to remain fully responsive, although LSP features will only become
      ;; available once the connection is established in the background.
      eglot-sync-connect 0

      ;; Activate Eglot in cross-referenced non-project files
      eglot-extend-to-xref t

      ;; Disable margin indicators to prevent line-height shifts caused by emoji
      ;; font rendering issues. This disables both `left-fringe' and `margin'
      ;; indicators.
      eglot-code-action-indications '(eldoc-hint))

;; Eglot optimization
(if init-file-debug
    (setq eglot-events-buffer-config '(:size 2000000 :format full))
  ;; This reduces log clutter to improves performance.
  (with-no-warnings
    (setq eglot-events-buffer-size 0))  ; Deprecated
  (setq jsonrpc-event-hook nil
        ;; Reduce memory usage and avoid cluttering *EGLOT events* buffer
        eglot-events-buffer-config '(:size 0 :format short)))

;;; Flymake

(setq flymake-show-diagnostics-at-end-of-line nil
      flymake-wrap-around nil)

;;; hl-line-mode

;; Highlighting the current window, reducing clutter and improving performance
(setq hl-line-sticky-flag nil
      global-hl-line-sticky-flag nil)

;;; icomplete

;; Do not delay displaying completion candidates in `fido-mode' or
;; `fido-vertical-mode'
(setq icomplete-compute-delay 0.01)

;;; flyspell

;; Improves flyspell performance by preventing messages from being displayed for
;; each word when checking the entire buffer.
(setq flyspell-issue-message-flag nil
      flyspell-issue-welcome-flag nil)

;;; ispell

;; In Emacs 30 and newer, disable Ispell completion to avoid annotation errors
;; when no `ispell' dictionary is set.
(setq text-mode-ispell-word-completion nil
      ispell-silently-savep t)

;;; ibuffer

(setq ibuffer-show-empty-filter-groups nil
      ibuffer-formats
      '((mark modified read-only locked
              " " (name 55 55 :left :elide)
              " " (size 8 -1 :right)
              " " (mode 18 18 :left :elide) " " filename-and-process)
        (mark " " (name 16 -1) " " filename)))

;;; xref

;; Enable completion in the minibuffer instead of the definitions buffer
(setq xref-show-definitions-function 'xref-show-definitions-completing-read
      xref-show-xrefs-function 'xref-show-definitions-completing-read)

;;; abbrev

(setq
 ;; Ensure the abbrev_defs file is stored in the correct location when
 ;; `user-emacs-directory' is modified, as it defaults to ~/.emacs.d/abbrev_defs
 ;; regardless of the change.
 abbrev-file-name (expand-file-name "abbrev_defs" user-emacs-directory)

 save-abbrevs 'silently)

;;; dabbrev

(setq dabbrev-upcase-means-case-search t

      dabbrev-ignored-buffer-modes
      '(archive-mode image-mode docview-mode tags-table-mode
                     pdf-view-mode)

      dabbrev-ignored-buffer-regexps
      '(;; - Buffers starting with a space (internal or temporary buffers)
        "\\` "
        ;; Tags files such as ETAGS, GTAGS, RTAGS, TAGS, e?tags, and GPATH,
        ;; including versions with numeric extensions like <123>
        "\\(?:\\(?:[EG]?\\|GR\\)TAGS\\|e?tags\\|GPATH\\)\\(<[0-9]+>\\)?"))

;;; Remove warnings from narrow-to-region, upcase-region...

(dolist (cmd '(list-timers narrow-to-region narrow-to-page
                           upcase-region downcase-region list-threads
                           erase-buffer scroll-left set-goal-column))
  (put cmd 'disabled nil))

(with-eval-after-load 'dired
  (put 'dired-find-alternate-file 'disabled nil))

;; Automatically reread from disk if the underlying file changes by
;; using the OS file change notification interface rather than
;; repeatedly polling to see if there are changes.
;;
;; Some systems don't do file notifications well; see
;; https://todo.sr.ht/~ashton314/emacs-bedrock/11
;; Set this to `nil' if Emacs is having trouble picking up changes.
(setopt auto-revert-avoid-polling t)
(setopt auto-revert-interval 5)
(setopt auto-revert-check-vc-info t)
(global-auto-revert-mode)

;; Save history of minibuffer: future invocations will have
;; recently-used selections sorted first
;; (savehist-mode)

;; Save existing clipboard content to the kill ring---useful if you've
;; copied something from an external program and then kill some text
;; in Emacs shortly after. Also, deduplicate kill ring contents.
(setopt save-interprogram-paste-before-kill t)
(setopt kill-do-not-save-duplicates t)

;; Don't ping url-looking things when running find-file
(setopt ffap-machine-p-known 'reject)

;;; Window management

;; Turning on `winner-mode' provides an "undo" function for resetting
;; your window layout.  We bind this to `C-c w u' for winner-undo and
;; `C-c w r' for winner-redo (see below).
(winner-mode 1)

(defcustom onghaik/windows-prefix-key "C-c w"
  "Configure the prefix key for window movement bindings.")

(define-prefix-command 'onghaik/windows-key-map)

(keymap-set 'onghaik/windows-key-map "u" 'winner-undo)
(keymap-set 'onghaik/windows-key-map "r" 'winner-redo)
(keymap-set 'onghaik/windows-key-map "n" 'windmove-down)
(keymap-set 'onghaik/windows-key-map "p" 'windmove-up)
(keymap-set 'onghaik/windows-key-map "b" 'windmove-left)
(keymap-set 'onghaik/windows-key-map "f" 'windmove-right)

(keymap-global-set onghaik/windows-prefix-key 'onghaik/windows-key-map)

;; Rebalance windows automatically when splitting
(setopt window-combination-resize t)

;; On macOS, make the first click raise the window but don't
;; reposition the cursor to where the click happened.
(setopt ns-click-through nil)

;; Prefer horizontal split on landscape monitors: `longest' is
;; default; can be `vertical' or `horizontal'.
;; See also the variable `split-width-threshold'.
(setopt split-window-preferred-direction 'longest)

;; Fix archaic defaults; justification: https://practicaltypography.com/one-space-between-sentences.html
(setopt sentence-end-double-space nil)

;; Make all confirmation prompts use `y' or `n'. Default is for some
;; prompts to ask for a full `yes' or `no' when the operation is
;; potentially dangerous. Commented out to keep the safer behavior.
; (setopt use-short-answers t)

;; Make right-click do something sensible and shift-drag behave better
(when (display-graphic-p)
  (mouse-shift-adjust-mode)
  (context-menu-mode))

;; Don't litter file system with *~ backup files; put them all inside
;; ~/.emacs.d/backup or wherever
;; (defun onghaik--backup-file-name (fpath)
;;   "Return a new file path of a given file path.
;; If the new path's directories does not exist, create them."
;;   (let* ((backupRootDir (concat user-emacs-directory "emacs-backup/"))
;;          (filePath (replace-regexp-in-string "[A-Za-z]:" "" fpath)) ; remove Windows driver letter in path
;;          (backupFilePath (replace-regexp-in-string "//" "/" (concat backupRootDir filePath "~"))))
;;     (make-directory (file-name-directory backupFilePath) (file-name-directory backupFilePath))
;;     backupFilePath))
;; (setopt make-backup-file-name-function 'onghaik--backup-file-name)

;; The above creates nested directories in the backup folder. If
;; instead you would like all backup files in a flat structure, albeit
;; with their full paths concatenated into a filename, then you can
;; use the following configuration:
;; (Run `'M-x describe-variable RET backup-directory-alist RET' for more help)
;;
;; (let ((backup-dir (expand-file-name "emacs-backup/" user-emacs-directory)))
;;   (setopt backup-directory-alist `(("." . ,backup-dir))))

;; Basic speedups

;; Emacs works really hard to be incredibly compatible out-of-the-box
;; with a wide variety of languages. That comes at the cost of a
;; little performance. These tell Emacs to assume left-to-right text
;; in all buffers.
;; Remove/comment if you read right-to-left languages (Arabic, Hebrew, etc.)
(setq-default bidi-paragraph-direction 'left-to-right)
(setq bidi-inhibit-bpa t)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Discovery aids
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Show the help buffer after startup---makes it a little bit like nano.
;; You can open and dismiss this buffer with `C-h C-q'.
(add-hook 'after-init-hook 'help-quick)

(setopt view-lossage-auto-refresh t)

;; which-key: shows a popup of available keybindings when typing a long key
;; sequence (e.g. C-x ...)
(use-package which-key
  :ensure nil ;; built-in
  :config
  (which-key-mode))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Minibuffer/completion/searching settings
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setq enable-recursive-minibuffers t ; Allow nested minibuffers

      ;; Keep the cursor out of the read-only portions of the.minibuffer
      minibuffer-prompt-properties
      '(read-only t intangible t cursor-intangible t face minibuffer-prompt))
(add-hook 'minibuffer-setup-hook #'cursor-intangible-mode)

;; For help, see: https://www.masteringemacs.org/article/understanding-minibuffer-completion

(setopt enable-recursive-minibuffers t)                ; Use the minibuffer whilst in the minibuffer
(setopt completion-cycle-threshold 1)                  ; TAB cycles candidates
(setopt completions-detailed t)                        ; Show annotations
(setopt tab-always-indent 'complete)                   ; When I hit TAB, try to complete, otherwise, indent
(setopt completion-styles '(basic initials substring)) ; Different styles to match input to candidates

(setopt minibuffer-visible-completions t)              ; Use ↑↓ to select candidates
(setopt completion-auto-help 'always)                  ; Open completion always; `lazy' another option
(setopt completions-max-height 20)                     ; This is an arbitrary value
(setopt completions-format 'one-column)                ; Makes it easier to scroll
(setopt completions-group t)

;; Eager completion setup: show *Completions* buffer immediately
(setopt completion-auto-select 'second-tab)            ; Much more eager
(setopt completion-eager-display t)                    ; Show the completions buffer immediately
(setopt completion-eager-update t)                     ; Update display as-you-type

;; Uncomment to get automatic inline completion previews
;(completion-preview-mode)

(keymap-set minibuffer-mode-map "TAB" 'minibuffer-complete) ; TAB acts more like how it does in the shell

;; For a fancier built-in completion option, try ido-mode,
;; icomplete-vertical, or fido-mode. See also the file extras/base.el

;(icomplete-vertical-mode)
;(fido-vertical-mode)
;(setopt icomplete-delay-completions-threshold 4000)


;; isearch is Emacs's built-in searching system
(use-package isearch
  :ensure nil                           ; already installed
  :bind
  (:map isearch-mode-map
        ("C-." . isearch-forward-thing-at-point)) ; Search for thing under cursor
  :custom
  (lazy-count-prefix-format "(%s/%s) ")
  (isearch-lazy-count t)                 ; show match count
  (isearch-allow-motion t)
  (isearch-allow-scroll t)               ; lets you scroll without breaking search
  (isearch-repeat-on-direction-change t) ; C-r immediately goes to previous match
  (isearch-wrap-pause 'no-ding))          ; Automatically wrap search to top
  

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Interface enhancements/defaults
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Display and user interface
;; By default, Emacs "updates" its ui more often than it needs to
(setq which-func-update-delay 1.0)
(with-no-warnings
  ;; Obsolete in >= 30.1
  (setq idle-update-delay which-func-update-delay))

(defalias #'view-hello-file #'ignore)  ; Never show the hello file

(setq
 ;; No beeping or blinking
 visible-bell nil
 ring-bell-function #'ignore

 ;; Position underlines at the descent line instead of the baseline.
 x-underline-at-descent-line t

 truncate-string-ellipsis "..."

 display-time-default-load-average nil ; Omit load average

 ;; Force the mouse to paste text at the active cursor position.
 mouse-yank-at-point t)

;; Buffer management
(setq custom-buffer-done-kill t

      ;; Disable auto-adding a new line at the bottom when scrolling.
      next-line-add-newlines nil

      ;; This setting forces Emacs to save bookmarks immediately after each
      ;; change. Benefit: you never lose bookmarks if Emacs crashes.
      bookmark-save-flag 1

      uniquify-buffer-name-style 'forward)

;;; imenu

;; Automatically rescan the buffer for Imenu entries when `imenu' is invoked
;; This ensures the index reflects recent edits.
(setq-default imenu-auto-rescan t)

;; Prevent truncation of long function names in `imenu' listings
(setq imenu-max-item-length 160)

;;; Tramp

(setq tramp-verbose 1
      remote-file-name-inhibit-cache 50
      ;; Disable lockfiles and auto-saves for remote files to eliminate lag
      remote-file-name-inhibit-locks t
      remote-file-name-inhibit-auto-save-visited t)

;; Mode line information
(setq line-number-mode t ; Show current line in modeline
      column-number-mode t ; Show current line in modeline
      mode-line-collapse-minor-modes nil) ; nil default, set to `t' to hide minor modes

(setq x-underline-at-descent-line nil           ; Prettier underlines
      switch-to-buffer-obey-display-actions t)   ; Make switching buffers more consistent

(setq show-trailing-whitespace nil      ; By default, don't underline trailing spaces
      indicate-buffer-boundaries 'left)  ; Show buffer top and bottom in the margin

;;; Scrolling

(setq
 ;; Enable horizontal scrolling
 mouse-wheel-tilt-scroll t
 mouse-wheel-flip-direction t
 
 ;; Enables faster scrolling. This may result in brief periods of inaccurate
 ;; syntax highlighting, which should quickly self-correct.
 fast-but-imprecise-scrolling t

 ;; Move point to top/bottom of buffer before signaling a scrolling error.
 scroll-error-top-bottom t

 ;; Keep screen position if scroll command moved it vertically out of the
 ;; window.
 scroll-preserve-screen-position t

 ;; Emacs recenters the window when the cursor moves past
 ;; `scroll-conservatively' lines beyond the window edge. A value over 101
 ;; disables recentering; the default (0) is too eager.
 scroll-conservatively 11

 ;; 1. Preventing automatic adjustments to `window-vscroll' for long lines.
 ;; 2. Resolving the issue of random half-screen jumps during scrolling.
 auto-window-vscroll nil

 ;; Horizontal scrolling
 hscroll-margin 2
 hscroll-step 1))

;; Smooth scrolling
(pixel-scroll-precision-mode)

;; If you use a mouse and scrolling seems a little jittery, you might
;; want to set this to `nil':
;(setopt pixel-scroll-precision-interpolate-mice nil)


;; Load context menu if enabled
(when (memq 'context-menu onghaik/ui-features)
  (when (and (display-graphic-p) (fboundp 'context-menu-mode))
    (add-hook 'after-init-hook #'context-menu-mode)))

;; Cursor
;; The blinking cursor is distracting and interferes with cursor settings in
;; some minor modes that try to change it buffer-locally (e.g., Treemacs).
(when (bound-and-true-p blink-cursor-mode)
  (blink-cursor-mode -1))

(setq
 ;; Don't blink the paren matching the one at point, it's too distracting.
 blink-matching-paren nil

 ;; Reduce rendering/line scan work by not rendering cursors or regions in
 ;; non-focused windows.
 highlight-nonselected-windows nil)

;; Update the cursor shape inside a terminal; e.g. when in insert mode
;; when using Evil (Vim emulation) change the cursor to a bar.
(setopt xterm-update-cursor t)

;; These are too personal to prescribe a default; uncomment and
;; configure according to your tastes
;(setopt indent-tabs-mode nil) ; Only use spaces to perform indentation
                                        ;(setopt tab-width 4)
;;; Text editing, indent, font, and formatting

(setq
 ;; Avoid automatic frame resizing when adjusting settings.
 global-text-scale-adjust-resizes-frames nil

 ;; A longer delay can be annoying as it causes a noticeable pause after each
 ;; deletion, disrupting the flow of editing.
 delete-pair-blink-delay 0.03)

(setq-default
 ;; Saves CPU cycles by preventing the display engine from continually
 ;; calculating and redrawing hollow cursors in inactive windows.
 cursor-in-non-selected-windows nil

 ;; Continue wrapped lines at whitespace rather than breaking in the
 ;; middle of a word.
 word-wrap t

 ;; Disable wrapping by default due to its performance cost.
 truncate-lines t

 ;; Configure automatic indentation to be triggered exclusively by newline and
 ;; DEL (backspace) characters.
 electric-indent-chars '(?\n ?\^?)

 ;; Prefer spaces over tabs. Spaces offer a more consistent default compared to
 ;; 8-space tabs. This setting can be adjusted on a per-mode basis as needed.
 indent-tabs-mode nil
 tab-width 4

 ;; We often split terminals and editor windows or place them side-by-side,
 ;; making use of the additional horizontal space.
 fill-column 80)

(setq
 ;; If enabled and `truncate-lines' is nil, soft wrapping will not occur when
 ;; the window is narrower than `truncate-partial-width-windows' characters.
 truncate-partial-width-windows nil

 ;; Enable indentation and completion using the TAB key
 tab-always-indent 'complete
 tab-first-completion 'word-or-paren-or-punct

 ;; Perf: Reduce command completion overhead.
 read-extended-command-predicate #'command-completion-default-include-p

 ;; Enable multi-line commenting which ensures that `comment-indent-new-line'
 ;; properly continues comments onto new lines.
 comment-multi-line t

 ;; Ensures that empty lines within the commented region are also commented out.
 ;; This prevents unintended visual gaps and maintains a consistent appearance.
 comment-empty-lines t

 ;; Disable the obsolete practice of end-of-line spacing.
 sentence-end-double-space nil

 ;; According to the POSIX, a line is defined as "a sequence of zero or more
 ;; non-newline characters followed by a terminating newline".
 require-final-newline t

 ;; Eliminate delay before highlighting search matches
 lazy-highlight-initial-delay 0

 ;; Only affect leading indentation. This prevents destroying mid-line visual
 ;; alignments, such as aligning variable assignments or trailing comments, by
 ;; ensuring spaces in the middle of a line are never converted to tabs.
 tabify-regexp (rx line-start (zero-or-more ?\t) ?\s (one-or-more blank))

 ;; Prevent Emacs filling commands (such as `fill-paragraph', `fill-region',
 ;; `auto-fill-mode', and Evil's `gq' operator) from inserting line breaks
 ;; inside text that is currently hidden via text properties. This prevents
 ;; accidental corruption of folded outlines (e.g., in Org or Outline mode) and
 ;; concealed markup (e.g., hidden Markdown URLs).
 fill-nobreak-invisible t)

;; Use common keystrokes by default
;; (cua-mode)

;; Makes it easier to repeat commands; `C-x o C-x o' becomes `C-x o o'
;; See https://karthinks.com/software/it-bears-repeating/
(repeat-mode)

;; Display line numbers in programming mode
(add-hook 'prog-mode-hook 'display-line-numbers-mode)
(setq-default display-line-numbers-width 3 ; Set a minimum width
              display-line-numbers-widen t)


;; Nice line wrapping when working with text
(add-hook 'text-mode-hook 'visual-line-mode)

(setopt global-hl-line-sticky-flag 'window) ; Every window gets own hl-line instance
(global-hl-line-mode)

;; Use this to enable the line highlight in only certain modes:
;(let ((hl-line-hooks '(text-mode-hook prog-mode-hook)))
;  (mapc (lambda (hook) (add-hook hook 'hl-line-mode)) hl-line-hooks))

;; Show matching delimiters
(setq show-paren-delay 0.1
      show-paren-highlight-openparen t
      show-paren-when-point-inside-paren t
      show-paren-when-point-in-periphery t
      show-paren-mode t
      show-paren-style 'expression   ; default is 'parenthesis and just does delimiters
      show-paren-context-when-offscreen 'overlay)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Tab-bar configuration
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Show the tab-bar as soon as tab-bar functions are invoked
(setopt tab-bar-show 1)

;; Add the time to the tab-bar, if visible
(add-to-list 'tab-bar-format 'tab-bar-format-align-right 'append)
(add-to-list 'tab-bar-format 'tab-bar-format-global 'append)
(setopt display-time-format "%a %F %T")
(setopt display-time-interval 1)
(display-time-mode)

;; A transient menu to make working with the tab-bar easier
;; The `transient' library is built-in and makes defining little menus
;; easy to work with. Activate this menu with `C-c C-t'.
(use-package transient
  :ensure nil                           ; built-in
  :config
  ;; You can define as many of these as you like
  (transient-define-prefix tab-bar-transient ()
    "Tab-bar menu"
    [["Creation"
      ("t" "new tab" tab-bar-new-tab)
      ("n" "next command in new tab" other-tab-prefix)]
     ["Movement"
      ("j" "jump to tab" tab-switch)
      ("h" "move left" tab-bar-move-tab-backward :transient t)
      ("l" "move right" tab-bar-move-tab :transient t)]]
    [["Management"
      ("r" "rename tab" tab-rename)]]
    [[""
      ("RET" "Done" transient-quit-one)]])
  :bind (:map global-map
              ("C-c C-t" . tab-bar-transient)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Theme
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(require 'theme-config)

(provide 'personal-settings)
;;; personal-settings.el ends here
