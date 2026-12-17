;;; early-init.el --- Early initialization  -*- lexical-binding: t; -*-
;;; Commentary:
;;
;;; Code:

(setq load-prefer-newer t)

(setq minimal-emacs--backup-gc-cons-threshold gc-cons-threshold)
(setq minimal-emacs--backup-gc-cons-percentage gc-cons-percentage)
(setq gc-cons-threshold most-positive-fixnum)
(setq gc-cons-percentage 1.0)

;; Paths
(setq my-user-directory user-emacs-directory)
(setq my-var-directory
      (expand-file-name "var/" my-user-directory))
(setq my-lisp-directory
      (expand-file-name "lisp/" my-user-directory))
(setq my-modules-directory
      (expand-file-name "modules/" my-lisp-directory))
(setq my-plugins-directory
      (expand-file-name "plugins/" my-user-directory))

(setq minimal-emacs-user-directory
      (expand-file-name "init/" my-lisp-directory))
(setq custom-theme-directory
      (expand-file-name "themes/" my-user-directory))

;; early-init.el starts here
(push my-lisp-directory load-path)
(push my-modules-directory load-path)
(push my-plugins-directory load-path)

(setq package-user-dir (expand-file-name "elpa" my-var-directory))
(setq custom-file (expand-file-name "custom.el" my-var-directory))

;; Reduce cluttering
;;
;; Emacs, by default, stores various configuration files, caches, backups,
;; and other data in the ~/.emacs.d directory. Over time, this directory can
;; become cluttered with numerous files, making it difficult to manage and
;; maintain.
;;
;; A common solution to is installing the no-littering package; however,
;; this package is not essential. An alternative lightweight approach is to
;; change the default ~/.emacs.d directory to ~/.emacs.d/var/, which will
;; contain all the files that Emacs typically stores in the base directory.
(setq user-emacs-directory my-var-directory)
(require 'utils)

(setq minimal-emacs-package-initialize-and-refresh nil)
(setq minimal-emacs-gc-cons-percentage 0.1)
(setq minimal-emacs-gc-cons-threshold (* 40 1024 1024))
(setq minimal-emacs-load-pre-early-init nil)
(setq minimal-emacs-load-post-early-init nil)
(setq minimal-emacs-load-pre-init nil)
(setq minimal-emacs-load-post-init nil)
(setq minimal-emacs-load-compiled-init-files t)

(load-file (expand-file-name
            "minimal-early-init-config.el"
            minimal-emacs-user-directory))

;; Set up package archives (configuring `package.el') if not Guix
(require 'os-detection)
(unless (or (onghaik/is-guix-system)
	    (executable-find "guix"))
  (require 'package-config))

(provide 'early-init)
;;; early-init.el ends here
