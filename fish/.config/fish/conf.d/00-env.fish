# Loaded before plugin conf.d files (nvm.fish reads nvm_default_version at startup).
set -g fish_greeting
set -g nvm_default_version v26.13.1
fish_add_path -g ~/.local/bin

# WSL appends the Windows PATH (/mnt/c/...). Every command lookup searches it over the
# slow 9P mount, which made tide's prompt take ~2.5s. Drop it; the Windows tools we use
# are symlinked into ~/.local/bin instead (code, clip.exe, powershell.exe, ...).
set -gx PATH (string match -v -- '/mnt/c/*' $PATH)
