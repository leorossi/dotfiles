#!/bin/bash

# GitHub clone function - clones repos into target-directory/owner/repo
# Usage: gclone <github-url> [target-directory]
# Example: gclone https://github.com/owner/repo.git ~/Workspace
#          gclone git@github.com:owner/repo.git ~/Workspace
# If target-directory is not provided, uses $GCLONE_TARGET_DIR or $HOME/Workspace
export GCLONE_TARGET_DIR="$HOME/Workspace/github"
gclone() {
  if [ -z "$1" ]; then
    echo "Usage: gclone <github-url> [target-directory]"
    echo "Example: gclone https://github.com/owner/repo.git ~/Workspace"
    return 1
  fi

  local repo_url="$1"
  local target_dir="${2:-${GCLONE_TARGET_DIR:-$HOME/Workspace}}"

  # Extract owner and repo name from various URL formats
  # Compatible with both bash and zsh
  local owner repo
  if [[ "$repo_url" =~ ^https://github\.com/([^/]+)/([^/]+)(\.git)?$ ]]; then
    if [ -n "$ZSH_VERSION" ]; then
      owner="${match[1]}"
      repo="${match[2]}"
    else
      owner="${BASH_REMATCH[1]}"
      repo="${BASH_REMATCH[2]}"
    fi
  elif [[ "$repo_url" =~ ^git@github\.com:([^/]+)/([^/]+)(\.git)?$ ]]; then
    if [ -n "$ZSH_VERSION" ]; then
      owner="${match[1]}"
      repo="${match[2]}"
    else
      owner="${BASH_REMATCH[1]}"
      repo="${BASH_REMATCH[2]}"
    fi
  elif [[ "$repo_url" =~ ^github\.com/([^/]+)/([^/]+)(\.git)?$ ]]; then
    if [ -n "$ZSH_VERSION" ]; then
      owner="${match[1]}"
      repo="${match[2]}"
    else
      owner="${BASH_REMATCH[1]}"
      repo="${BASH_REMATCH[2]}"
    fi
  else
    echo "Error: Invalid GitHub URL format: $repo_url"
    echo "Supported formats:"
    echo "  https://github.com/owner/repo.git"
    echo "  git@github.com:owner/repo.git"
    echo "  github.com/owner/repo"
    return 1
  fi

  # Remove .git suffix if present
  repo="${repo%.git}"

  # Create target directory structure
  local clone_path="$target_dir/$owner/$repo"
  
  # Create parent directory if it doesn't exist
  mkdir -p "$target_dir/$owner"

  # Clone the repository
  echo "Cloning $owner/$repo into $clone_path..."
  git clone "$repo_url" "$clone_path"

  if [ $? -eq 0 ]; then
    echo "Successfully cloned to $clone_path"
    cd "$clone_path"
  else
    echo "Failed to clone repository"
    return 1
  fi
}
