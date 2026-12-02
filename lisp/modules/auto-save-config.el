;;; auto-save-config.el --- Configure auto save      -*- lexical-binding: t; -*-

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

;; Prevent data loss in case of crashes

;;; Code:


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

;; Enable `auto-save-mode' to prevent data loss. Use `recover-file' or
;; `recover-session' to restore unsaved changes.
(setq auto-save-default t)

;; Trigger an auto-save after 300 keystrokes
(setq auto-save-interval 300)

;; Trigger an auto-save 30 seconds of idle time.
(setq auto-save-timeout 30)

(provide 'auto-save-config)
;;; auto-save-config.el ends here
