;;; utils.el --- Utils for my Emacs config           -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Kyle

;; Author: Kyle <kyle@portandum>
;; Keywords: 

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; 

;;; Code:

;;; Variables

(defvar lightemacs-verbose nil
  "Enable displaying verbose messages.")

(defvar lightemacs-debug nil
  "Enable displaying debug messages.")

(defvar my-load-compiled-init-files nil
  "If non-nil, attempt to load byte-compiled .elc for init files.
This will enable Lightemacs to load byte-compiled or possibly native-compiled
init files for the following initialization files: init.el, pre-init.el,
post-init.el, pre-early-init.el, and post-early-init.el.")

;;; Misc functions

(defun my--message (prefix format-string &rest args)
  "Display FORMAT-STRING with PREFIX and ARGS using `message'.
If FORMAT-STRING is nil, clear the echo area."
  (apply #'message (and format-string (concat prefix format-string)) args))

(defmacro my-verbose-message (format-string &rest args)
  "Display FORMAT-STRING with ARGS when verbose or debug logging is enabled.
Evaluate FORMAT-STRING and ARGS only when logging is enabled."
  (declare (indent 0) (debug (form &rest form)))
  `(when (or my-verbose my-debug)
     (my--message "[my] " ,format-string ,@args)))

;;; early-init.el and init.el functions

(defun my--remove-el-file-suffix (filename)
  "Remove the Elisp suffix from FILENAME and return it (.el, .elc, .el.gz...).
FILENAME is the full or relative path of the file as a string."
  (let ((suffixes (apply #'append
                         (mapcar (lambda (ext)
                                   (list (concat ".elc" ext)
                                         (concat ".el" ext)))
                                 load-file-rep-suffixes))))
    (catch 'done
      (dolist (suffix suffixes)
        (when (string-suffix-p suffix filename)
          (setq filename (substring filename 0 (- (length suffix))))
          (throw 'done t))))
    filename))

(defun my-load-user-init (file &optional no-error)
  "Load a file of Lisp init file named FILENAME.
If optional second arg NO-ERROR is non-nil, report no error if FILE doesn't
  exist."
  (if my-load-compiled-init-files
      (progn
        ;; Remove the file suffix (.el, .el.gz, etc.) to let the `load' function
        ;; select between .el and .elc files.
        (setq file (my--remove-el-file-suffix file))
        (load file no-error (not (bound-and-true-p init-file-debug))))
    (load file
          no-error
          (not (bound-and-true-p init-file-debug))
          :nosuffix)))

;;; Helper functions for my modules

(defmacro my-module-setq-maybe (name &rest args)
  "Apply the variable-value pairs in ARGS as defaults for module NAME.

If `my-NAME-inhibit-defaults' is non-nil, skip all assignments
without evaluating their value expressions."
  (declare (indent 1) (debug t))
  (let ((inhibit-var (intern (format "my-%s-inhibit-defaults" name)))
        (pairs args)
        targets)
    (while pairs
      (push (car pairs) targets)
      (setq pairs (cddr pairs)))
    `(progn
       (defvar ,inhibit-var nil
         ,(format "When non-nil, skip default settings for `%s'." name))
       ;; Runtime: Single optimized check
       (unless (bound-and-true-p ,inhibit-var)
         (with-suppressed-warnings ((free-vars ,@targets))
           (setq ,@args))))))

(defmacro my-module-defaults (name &rest body)
  "Evaluate BODY to configure defaults for module NAME.

NAME is an unquoted symbol or a string.
If `my-NAME-inhibit-defaults' is non-nil, skip BODY."
  (declare (indent 1) (debug (sexp body)))
  (let ((inhibit-var (intern (format "my-%s-inhibit-defaults" name))))
    `(progn
       (unless (special-variable-p ',inhibit-var)
         (defvar ,inhibit-var nil
           ,(format "When non-nil, skip default settings for `%s'." name)))
       ;; Runtime: Single optimized check
       (unless (bound-and-true-p ,inhibit-var)
         ,@body))))

(defun my-module-load (modules)
  "Load the features in MODULES in order using `load-path'."
  (dolist (feature-symbol modules)
    (my-verbose-message "Load module: %s" feature-symbol)
    (require feature-symbol)))

(provide 'utils)
;;; utils.el ends here
