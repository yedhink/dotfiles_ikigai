function upd -d "Update all packages in macOs"
    set -l fish_trace 1  # Enables command tracing (like zsh's set -x)
    brew update && brew upgrade
    brew upgrade --cask --greedy
    nvim --headless +"Lazy sync" +qa
    sync_dots
end

# rebase strategy 
function gsyncr
    set defaultBranch "main"
    if git branch --list "master" | grep -q "master"
        set defaultBranch "master"
    end
    git checkout "$defaultBranch"
    git pull origin "$defaultBranch"
    git checkout -
    git rebase "$defaultBranch"
end

# merge strategy 
function gsyncm
    set defaultBranch "main"
    if git branch --list "master" | grep -q "master"
        set defaultBranch "master"
    end
    git checkout "$defaultBranch"
    git pull origin "$defaultBranch"
    git checkout -
    git merge "$defaultBranch"
end

function gcom
    set defaultBranch "main"
    if git branch --list "master" | grep -q "master"
        set defaultBranch "master"
    end
    git checkout "$defaultBranch"
end


function gcob -d "Fuzzy-find and checkout a branch"
  git branch --sort="-committerdate" | grep -v HEAD | string trim | fzf | read -l result; and git checkout "$result"
end

function sync_dots -d "Sync new config changes into dotfiles repo"
  ruby ~/.dotfiles/scripts/sync_dots.rb
end

function fzf_ctrl_f
    set fzf_file (fd . | fzf)
    if test -z "$fzf_file"
        return
    else
        if test -f "$fzf_file"
            v "$fzf_file"
        else
            cd "$fzf_file"
        end
    end
end

# Ctrl+F to open fzf file/dir selector
bind \cf fzf_ctrl_f

function pgbigbinarydumprestore
    if test (count $argv) -eq 0
        set dbpath_arg (ls -1t ~/Downloads/*.dump 2>/dev/null | head -n 1)
    else
        set dbpath_arg (string join ' ' $argv)
    end
    
    if test -z "$dbpath_arg"
        echo "Provide proper path to database dump as argument to this command."
        return 1
    end
    
    set repository_name (git rev-parse --show-toplevel | awk -F'/' '{print $NF}' | awk '{$1=$1};1')
    set local_db_name "$repository_name"_development
    set local_db_recreate_cmd "rails db:drop db:create"
    # Change user name from ikigai to whatever is your postgres user's name
    set restore_cmd "pg_restore --verbose --clean --no-acl --no-owner -h localhost -U ikigai -d $local_db_name \"$dbpath_arg\""
    
    echo "Restoring database dump from $dbpath_arg into $local_db_name..."
    echo
    eval $local_db_recreate_cmd
    eval $restore_cmd
end
