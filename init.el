;;; init.el --- My init file for Emacs -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

;;; Minimal init.el

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Initial phase
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(require 'utils)

;;; Load: minimal-emacs.d init

(if (boundp 'minimal-emacs-user-directory)
    (my-load-user-init
     (expand-file-name "minimal-init-config.el" minimal-emacs-user-directory))
  (error "Undefined: minimal-emacs-user-directory"))

;; Load the custom file if it exists.  Among other settings, this will
;; have the list `package-selected-packages', so we need to load that
;; before adding more packages.  The value of the `custom-file'
;; variable must be set appropriately, by default the value is nil.
;; This can be done here, or in the early-init.el file.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (and custom-file
           (file-exists-p custom-file))
  (load custom-file nil :nomessage))

;; update the `load-path' to include the modules path
(let ((modules (expand-file-name "./lisp/modules/" user-emacs-directory)))
  (when (file-directory-p modules)
    (message "adding modules to load-path: %s" modules)
    (add-to-list 'load-path modules)))

;; (require 'personal-config)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Packages phase
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Collect list of packages to install.  This phase is not needed if
;; manage the installed packages with Guix or Nix.  It is also not
;; needed if you do not need to install packages for a
;; module.

;; Add package definitions for completion packages to
;; `package-selected-packages' if Guix not installed.
(require 'os-detection)
(unless (or (onghaik/is-guix-system)
	    (executable-find "guix"))
  
  ;; (my-module-load
  ;;  '(base-packages
  ;;    dev-packages
  ;;    org-packages
  ;;    toc-packages
  ;;    denote-packages))
  (require 'base-packages)
  (require 'dev-packages)
  (require 'org-packages)
  (require 'toc-packages)
  (require 'denote-packages)
  ;; (require 'markdown-packages)
  ;; (require 'magit-packages)
  ;; (require 'navigation-packages)
  ;; (require 'completion-packages)
  ;; (require 'flycheck-packages)
  ;; (require 'yasnippet-packages)
  ;; (require 'tex-packages)


  ;; Install the packages listed in the `package-selected-packages'
  ;; list.
  (package-install-selected-packages :noconfirm))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Configuration phase
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Modules to configure Emacs.

;; (my-module-load
;;  '(core-config
;; base-config
;;    dev-config
;;    org-config
;;    toc-config
;;    denote-config))
(require 'core-config)
(require 'base-config)
(require 'dev-config)
(require 'org-config)
(require 'toc-config)
(require 'denote-config)

;; Profile emacs startup
(defun onghaik/display-startup-time ()
  "Display the startup time after Emacs is fully initialized."
  (message "Emacs loaded in %s."
           (emacs-init-time)))
(add-hook 'emacs-startup-hook #'onghaik/display-startup-time)

;; Set default coding system (especially for Windows)
;; (set-default-coding-systems 'utf-8)

;; If Emacs has been idle for 15+ seconds, perform a GC run.
;; From https://akrl.sdf.org/#orgc15a10d
;; (run-with-idle-timer 15 t #'garbage-collect)

(provide 'init)
;;; init.el ends here
