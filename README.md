以下実行する
```bash
git clone https://github.com/tmux-plugins/tpm ~/dotfiles-fujimo/tmux/plugins/tpm
ln -s ~/dotfiles-fujimo/tmux/.tmux.conf ~/.tmux.conf
ln -s ~/dotfiles-fujimo/.bashrc ~/.bashrc
mkdir -p ~/.emacs.d
ln -s ~/dotfiles-fujimo/emacs/init.el ~/.emacs.d/init.el
```

## VS Code (Windows側のユーザー設定)
Windows ではシンボリックリンクに管理者権限が要るため、コピーで同期する。
```bash
~/dotfiles-fujimo/vscode/sync.sh push   # dotfiles -> Windows
~/dotfiles-fujimo/vscode/sync.sh pull   # Windows -> dotfiles (UIで変えた後)
```
