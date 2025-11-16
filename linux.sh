#!/bin/bash

# ==============================================================================
# Linux Bash + Oh-My-Bash Automation Script
#
# This script configures a powerful Bash environment on Linux by:
# 1. Installing dependencies (git, curl, bash-completion).
# 2. Installing Oh-My-Bash framework.
# 3. Setting the theme to 'robbyrussell'.
# 4. Enabling useful plugins.
# 5. Setting Bash as the default shell.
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
print_info "Starting Linux Bash + Oh-My-Bash setup..."

# Check if running on Linux
if [[ "$OSTYPE" != "linux-gnu"* ]]; then
    print_error "This script is for Linux only. Detected OS: $OSTYPE"
    exit 1
fi

# --- Detect Package Manager and Install Packages ---
detect_pkg_manager() {
    if command -v apt-get &> /dev/null; then
        echo "apt-get"
    elif command -v dnf &> /dev/null; then
        echo "dnf"
    elif command -v yum &> /dev/null; then
        echo "yum"
    else
        print_error "No supported package manager found (apt-get, dnf, yum)."
        exit 1
    fi
}

PKG_MANAGER=$(detect_pkg_manager)
print_info "Using package manager: $PKG_MANAGER"

install_packages() {
    print_info "Updating package list and installing dependencies..."
    if [[ "$PKG_MANAGER" == "apt-get" ]]; then
        sudo apt-get update && sudo apt-get install -y bash git curl bash-completion
    elif [[ "$PKG_MANAGER" == "dnf" ]]; then
        sudo dnf install -y bash git curl bash-completion
    elif [[ "$PKG_MANAGER" == "yum" ]]; then
        sudo yum install -y bash git curl bash-completion
    fi
    print_success "Dependencies installed."
}

# --- Install and Configure Oh-My-Bash ---
install_oh_my_bash() {
    if [ -d "$HOME/.oh-my-bash" ]; then
        print_info "Oh-My-Bash is already installed."
    else
        print_info "Installing Oh-My-Bash..."
        # The install script backs up the existing .bashrc
        bash -c "$(curl -fsSL https://raw.githubusercontent.com/ohmybash/oh-my-bash/master/tools/install.sh)"
        print_success "Oh-My-Bash installed."
    fi
}

configure_oh_my_bash() {
    print_info "Configuring ~/.bashrc..."

    # Backup the new .bashrc before modifying
    cp "$HOME/.bashrc" "$HOME/.bashrc.omb-setup-backup"

    # Set the theme to robbyrussell
    sed -i.bak 's/^OSH_THEME="[^"]*"/OSH_THEME="robbyrussell"/' "$HOME/.bashrc"

    # Enable plugins (git and bash-completion are essential)
    sed -i 's/^plugins=(git)/plugins=(git bash-completion)/' "$HOME/.bashrc"

    print_success "Configuration updated."
}

# --- Set Default Shell ---
set_default_shell() {
    # Check if the current shell is already bash
    if [[ "$SHELL" == "$(which bash)" ]]; then
        print_info "Bash is already the default shell."
    else
        print_info "Changing default shell to Bash..."
        # Use chsh to change shell, which requires user interaction for password
        chsh -s "$(which bash)"
        print_success "Default shell changed to Bash."
    fi
}

# --- Execute Steps ---
install_packages
install_oh_my_bash
configure_oh_my_bash
set_default_shell

echo ""
print_success "Linux Bash setup is complete!"
print_info "Please restart your terminal or run 'source ~/.bashrc' to apply changes."
