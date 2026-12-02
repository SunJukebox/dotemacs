;;; buffer-manage-config.el --- Configure buffer management  -*- lexical-binding: t; -*-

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

(use-package ibuffer
  :ensure nil ;; built-in
  :hook (ibuffer-mode . hl-line-mode)
  :bind (("C-x C-b" . ibuffer)
         :map ibuffer-mode-map
         ("* f" . ibuffer-mark-by-file-name-regexp)
         ("* g" . ibuffer-mark-by-content-regexp) ; "g" is for "grep"
         ("* n" . ibuffer-mark-by-name-regexp)
         ("s n" . ibuffer-do-sort-by-alphabetic)  ; "sort name" mnemonic
         ("/ g" . ibuffer-filter-by-content))
  ;; :custom
  ;; (ibuffer-expert t)
  ;; (ibuffer-display-summary nil)
  ;; (ibuffer-use-other-window nil)
  ;; (ibuffer-show-empty-filter-groups nil)
  ;; (ibuffer-movement-cycle nil)
  ;; (ibuffer-default-sorting-mode 'filename/process)
  ;; (ibuffer-use-header-line t)
  ;; (ibuffer-default-shrink-to-minimum-size nil)
  ;; (ibuffer-saved-filter-groups nil)
  :config
  (setq ibuffer-show-empty-filter-groups nil
        ibuffer-formats
        '((mark modified read-only locked
                " " (name 55 55 :left :elide)
                " " (size 8 -1 :right)
                " " (mode 18 18 :left :elide) " " filename-and-process)
          (mark " " (name 16 -1) " " filename))))

(provide 'buffer-manage-config)
;;; buffer-manage-config.el ends here
