;;; comint-config.el --- Configure comint -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package comint
  :ensure nil ; built-in
  ;; :custom
  ;; ;; Make sure comint's prompt is always read-only. I don't like accidentally
  ;; ;; deleting part of the prompt, that is just confusing.
  ;; (comint-prompt-read-only t)
  ;; ;; Buffer's max size is 2KiB, default 1KiB is a bit small.
  ;; (comint-buffer-maximum-size (* 2 1024))
  :config
  (setq ansi-color-for-comint-mode t ; Renders native ANSI colors in the shell
      comint-prompt-read-only t
      comint-buffer-maximum-size 4096
      ;; Move the cursor to the bottom when the process prints new output
      comint-move-point-for-output t
      ;; Scroll the window viewport down when new output arrives
      comint-scroll-to-bottom-on-output t
      ;; Snap the view back down to the prompt the moment you start typing
      comint-scroll-to-bottom-on-input t))

(provide 'comint-config)
;;; comint-config.el ends here
