#!/bin/bash

# ==============================================================================
# macOS Zsh + Oh-My-Zsh Automation Script
#
# This script configures a powerful Zsh environment on macOS by:
# 1. Checking for Homebrew.
# 2. Installing dependencies (zsh, git, curl) via Homebrew.
# 3. Installing Oh-My-Zsh framework.
# 4. Setting the theme to 'robbyrussell'.
# 5. Installing and enabling plugins (autosuggestions, syntax highlighting).
# 6. Setting Zsh as the default shell.
# ==============================================================================

# Exit immediately if a command exits with a non-zero status.
set -e

# --- Helper Functions ---
print_success() {
    echo -e "\e[32m[SUCCESS]\e[0m $1"
}

print_info() {
    echo -e "\e[34m[INFO]\e[0m $1"
}

print_error() {
    echo -e "\e[31m[ERROR]\e[0m $1"
}

# --- Main Logic ---
print_info "Starting macOS Zsh + Oh-My-Zsh setup..."

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    print_error "This script is for macOS only. Detected OS: $OSTYPE"
    exit 1
fi

# --- Check for Homebrew ---
if ! command -v brew &> /dev/null; then
    print_error "Homebrew is not installed. Please install it first:"
    echo "/bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
    exit 1
fi
print_success "Homebrew found."

# --- Install Dependencies via Homebrew ---
install_packages() {
    print_info "Installing Zsh, Git, and Curl via Homebrew..."
    brew install zsh git curl
    print_success "Dependencies installed."
}

# --- Install and Configure Oh-My-Zsh ---
install_oh_my_zsh() {
    if [ -d "$HOME/.oh-my-zsh" ]; then
        print_info "Oh-My-Zsh is already installed."
    else
        print_info "Installing Oh-My-Zsh..."
        # RUNZSH=no prevents the installer from changing the shell immediately
        RUNZSH=no sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
        print_success "Oh-My-Zsh installed."
    fi
}

install_zsh_plugins() {
    print_info "Installing Zsh plugins..."
    ZSH_CUSTOM=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}

    if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
        git clone https://github.com/zsh-users/zsh-autosuggestions $ZSH_CUSTOM/plugins/zsh-autosuggestions
    fi
    if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git $ZSH_CUSTOM/plugins/zsh-syntax-highlighting
    fi
    print_success "Plugins installed."
}

configure_oh_my_zsh() {
    print_info "Configuring ~/.zshrc..."

    # Backup the new .zshrc before modifying
    cp "$HOME/.zshrc" "$HOME/.zshrc.omb-setup-backup"

    # Set the theme to robbyrussell (it's the default, but we ensure it's set)
    sed -i.bak 's/^ZSH_THEME="[^"]*"/ZSH_THEME="robbyrussell"/' "$HOME/.zshrc"

    # Enable plugins
    sed -i 's/^plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' "$HOME/.zshrc"
    
    print_success "Configuration updated."
}

# --- Set Default Shell ---
set_default_shell() {
    # We want to use the brew-installed zsh, not the system one
    BREW_ZSH_PATH=$(brew --prefix)/bin/zsh
    if [[ "$SHELL" == "$BREW_ZSH_PATH" ]]; then
        print_info "Homebrew Zsh is already the default shell."
    else
        print_info "Changing default shell to Homebrew Zsh..."
        # Add the new shell to /etc/shells if it's not there
        if ! grep -q "$BREW_ZSH_PATH" /etc/shells; then
            echo "$BREW_ZSH_PATH" | sudo tee -a /etc/shells > /dev/null
        fi
        chsh -s "$BREW_ZSH_PATH"
        print_success "Default shell changed to Homebrew Zsh."
    fi
}

# --- Execute Steps ---
install_packages
install_oh_my_zsh
install_zsh_plugins
configure_oh_my_zsh
set_default_shell

echo ""
print_success "macOS Zsh setup is complete!"
print_info "Please restart your terminal to apply all changes."
