# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/tom/.docker/bin"
# End of Docker Desktop section.

if status is-interactive
    # Commands to run in interactive sessions can go here
end

# Configure Linuxbrew if it is installed
if test -e /home/linuxbrew/.linuxbrew/bin/brew
  eval (/home/linuxbrew/.linuxbrew/bin/brew shellenv)
end

if test -d (brew --prefix)"/share/fish/completions"
    set -g fish_complete_path $fish_complete_path (brew --prefix)/share/fish/completions
end

if test -d (brew --prefix)"/share/fish/vendor_completions.d"
    set -g fish_complete_path $fish_complete_path (brew --prefix)/share/fish/vendor_completions.d
end

