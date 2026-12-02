;;; ediff-config.el --- Configure ediff              -*- lexical-binding: t; -*-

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

(use-package ediff
  :ensure nil ;; built-in
  :defer t
  ;; :custom
  ;; (ediff-keep-variants nil)
  ;; (ediff-make-buffers-readonly-at-startup 't)
  ;; (ediff-merge-revisions-with-ancestor 't)
  ;; (ediff-show-clashes-only 't)
  ;; ;; ediff splits should be made horizontally, producing several vertical windows
  ;; (ediff-split-window-function #'split-window-horizontally)
  ;; ;; Keep ediff control buffer in the same frame as the diff-ed contents
  ;; (ediff-window-setup-function #'ediff-setup-windows-plain)
  :config
  ;; Configure Ediff to use a single frame and split windows horizontally
  (setq ediff-window-setup-function 'ediff-setup-windows-plain
        ediff-split-window-function 'split-window-horizontally))

(provide 'ediff-config)
;;; ediff-config.el ends here
