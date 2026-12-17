;;; avy-config.el --- Configure avy                  -*- lexical-binding: t; -*-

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

(use-package avy
  :commands (avy-goto-char
             avy-goto-word-0
             avy-goto-word-1
             avy-goto-char-2
             avy-goto-char-timer
             avy-goto-line
             avy-next)
  :init
  (setq
   ;; List of modes to ignore when searching for candidates.
   avy-ignored-modes '(image-mode doc-view-mode pdf-view-mode exwm-mode)
   ;; Determine the list of windows to consider in search of candidates.
   avy-all-windows nil
   ;; The alternative 'avy-all-windows' for use with M-x
   ;; universal-argument.
   avy-all-windows-alt t
   ;; When non-nil, a gray background will be added during the selection.
   avy-background nil
   ;; This is unpredictible
   avy-single-candidate-jump nil)

  (keymap-global-set "C-:" #'avy-goto-char)
  (keymap-global-set "C-'" #'avy-goto-char-2)
  (with-eval-after-load 'org
    ;; Preserve the global Avy navigation binding C-' inside Org buffers. By
    ;; default, `org-mode-map' intercepts C-' for `org-cycle-agenda-files',
    ;; taking precedence over `global-map'. We rebind it here after Org loads
    ;; to avoid a void-variable error and maintain consistent jump behavior.
    (with-suppressed-warnings ((free-vars org-mode-map))
      (define-key org-mode-map (kbd "C-'") #'avy-goto-char-2)))
  (keymap-global-set "M-g j" #'avy-goto-char-timer)  ;; TODO: Change?
  (keymap-global-set "M-g w" #'avy-goto-word-1)
  ;; Conflicts with Consult: (TODO)
  ;; (keymap-global-set "M-g f" #'avy-goto-line)
  ;; (keymap-global-set "M-g e" #'avy-goto-word-0)
  (keymap-global-set "M-g W" #'avy-goto-word-0)
  (keymap-global-set "M-g l" #'avy-goto-line))

(provide 'avy-config)
;;; avy-config.el ends here
