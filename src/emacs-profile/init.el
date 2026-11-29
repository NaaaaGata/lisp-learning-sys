;;; init.el --- Emacs 31 terminal + Python -*- lexical-binding: t; -*-

;; Keep Customize's saved settings separate from the main config.
;; Old custom.el remains on disk, but is not loaded automatically to avoid
;; overriding the selected color theme with older face customizations.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

;; Make Homebrew and uv-installed executables available on Apple Silicon Macs.
(dolist (dir '("/opt/homebrew/bin" "~/.local/bin"))
  (let ((expanded (expand-file-name dir)))
    (when (file-directory-p expanded)
      (add-to-list 'exec-path expanded)
      (setenv "PATH" (concat expanded path-separator (getenv "PATH"))))))

;; Apply the dark theme at startup, again after terminal initialization.
(defun my/activate-dark-theme ()
  "Use Modus Vivendi, disabling previously enabled themes."
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme 'modus-vivendi t))
(my/activate-dark-theme)
(add-hook 'emacs-startup-hook #'my/activate-dark-theme)

;; Basic editing defaults.
(setq inhibit-startup-screen t)
(global-display-line-numbers-mode 1)
(show-paren-mode 1)
(delete-selection-mode 1)

;; Python REPL, indentation and LSP server.
(setq python-shell-interpreter "python3.13"
      python-indent-offset 4)
(require 'eglot)
(add-to-list 'eglot-server-programs
             '((python-mode python-ts-mode)
               "basedpyright-langserver" "--stdio"))

(defun my/python-start-eglot-if-available ()
  "Start Python language support when BasedPyright is installed."
  (when (executable-find "basedpyright-langserver")
    (eglot-ensure)))
(add-hook 'python-mode-hook #'my/python-start-eglot-if-available)
(add-hook 'python-ts-mode-hook #'my/python-start-eglot-if-available)

;; Optional popup completion. Does not block startup when missing.
(require 'package)
(package-initialize)
(when (require 'corfu nil t)
  (setq corfu-auto t
        corfu-auto-prefix 2
        corfu-auto-delay 0.2
        corfu-cycle t)
  (global-corfu-mode 1))

;; C-c C-p in a Python buffer: show the REPL below, keep focus on editor.
(defun my/python-repl-below ()
  "Display the Python interactive shell below the source buffer."
  (interactive)
  (unless (derived-mode-p 'python-mode 'python-ts-mode)
    (user-error "Open a Python file first"))
  (let ((editor-window (selected-window)))
    (run-python (python-shell-calculate-command) nil nil)
    (select-window editor-window)
    (let ((repl (process-buffer (python-shell-get-process))))
      (display-buffer repl
                      '((display-buffer-below-selected)
                        (window-height . 0.35))))))

(with-eval-after-load 'python
  (keymap-set python-mode-map "C-c C-p" #'my/python-repl-below)
  (when (boundp 'python-ts-mode-map)
    (keymap-set python-ts-mode-map "C-c C-p" #'my/python-repl-below)))

;;; init.el ends here

;; ========================================
;; Python実行環境（input対応）
;; ========================================

(require 'comint)

(defvar my/python-run-buffer "*Python Run*")
(defvar my/python-run-file-name nil)

(defun my/python-execute ()
  "現在のPythonファイルを対話モードで実行する。"
  (interactive)

  (unless buffer-file-name
    (user-error "Pythonファイルを先に保存してください"))

  (save-buffer)

  (let* ((file (expand-file-name buffer-file-name))
         (buf (get-buffer-create my/python-run-buffer))
         (uv (executable-find "uv")))

    (unless uv
      (user-error "uvが見つかりません"))

    ;; 前の実行プロセスを終了
    (when-let ((proc (get-buffer-process buf)))
      (delete-process proc))

    ;; 新しいPythonプロセスを起動
    (with-current-buffer buf
      (setq default-directory
            (file-name-directory file))

      (make-comint-in-buffer
       "python-run"
       buf
       uv
       nil
       "run" "python" "-u" "-i" file))

    (setq my/python-run-file-name file)

    ;; 実行画面を下に表示
    (display-buffer
     buf
     '((display-buffer-reuse-window
        display-buffer-below-selected)
       (window-height . 0.35)))))

(defun my/python-open-runner ()
  "実行環境を開く。未起動なら実行する。"
  (interactive)
  (if (and (get-buffer-process my/python-run-buffer)
           (equal buffer-file-name
                  my/python-run-file-name))
      (display-buffer
       my/python-run-buffer
       '((display-buffer-reuse-window
          display-buffer-below-selected)
         (window-height . 0.35)))
    (my/python-execute)))

(defun my/python-focus-runner ()
  "Python実行画面へ移動する。"
  (interactive)
  (if (get-buffer my/python-run-buffer)
      (pop-to-buffer my/python-run-buffer)
    (my/python-open-runner)))

;; Pythonモードのキー割り当て
(with-eval-after-load 'python
  (dolist (map (delq nil
                     (list python-mode-map
                           (and (boundp 'python-ts-mode-map)
                                python-ts-mode-map))))
    (keymap-set map "C-c C-p"
                #'my/python-open-runner)
    (keymap-set map "C-c C-c"
                #'my/python-execute)
    (keymap-set map "C-c C-z"
                #'my/python-focus-runner)))


;; プログラミング用バッファで括弧を自動補完
(add-hook 'prog-mode-hook #'electric-pair-local-mode)

;; 空の括弧内でBackspaceを押すと両方削除
(setq electric-pair-delete-adjacent-pairs t)

;; 対応する括弧を強調表示
(show-paren-mode 1)


(add-to-list 'load-path "~/EMACS_OBSIDIAN") ; ダウンロードしたパスに合わせて変更
(require 'obsidian)

;; ノートを保存する Vault フォルダ（事前に mkdir -p ~/Documents/MyVault 等で作成）
(setq obsidian-vault-directory "~/Documents/MyVault")
