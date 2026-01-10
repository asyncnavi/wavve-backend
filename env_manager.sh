#!/usr/bin/env bash
# Environment Manager for Wavve Backend
# This script helps you easily switch between different environments

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored messages
print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Show current environment
show_current_env() {
    echo ""
    print_info "Current Environment Configuration:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    if [ -f ".env" ]; then
        if [ -L ".env" ]; then
            local target=$(readlink .env)
            print_info ".env is a symlink to: $target"
        else
            print_info ".env file exists"
        fi

        # Show some key variables (without exposing secrets)
        if grep -q "MIX_ENV" .env 2>/dev/null; then
            local mix_env=$(grep "^MIX_ENV=" .env | cut -d '=' -f2)
            print_info "MIX_ENV: $mix_env"
        fi

        if grep -q "PHX_HOST" .env 2>/dev/null; then
            local host=$(grep "^PHX_HOST=" .env | cut -d '=' -f2)
            print_info "PHX_HOST: $host"
        fi

        if grep -q "PORT" .env 2>/dev/null; then
            local port=$(grep "^PORT=" .env | cut -d '=' -f2)
            print_info "PORT: $port"
        fi
    else
        print_warning "No .env file found!"
    fi
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

# Switch to a specific environment
switch_env() {
    local env=$1
    local env_file=".env.${env}"

    print_info "Switching to ${env} environment..."

    # Check if environment file exists
    if [ ! -f "$env_file" ]; then
        print_error "Environment file $env_file does not exist!"
        echo ""
        echo "Available environments:"
        ls .env.* 2>/dev/null | grep -v ".env.example" | sed 's/.env./  - /' || echo "  (none found)"
        exit 1
    fi

    # Backup current .env if it exists and is not a symlink
    if [ -f ".env" ] && [ ! -L ".env" ]; then
        print_info "Backing up current .env to .env.backup"
        cp .env .env.backup
    fi

    # Copy the environment file
    cp "$env_file" .env
    print_success "Switched to ${env} environment"

    # Show what was loaded
    show_current_env
}

# Initialize environment from example
init_env() {
    print_info "Initializing environment from .env.example..."

    if [ ! -f ".env.example" ]; then
        print_error ".env.example file not found!"
        exit 1
    fi

    if [ -f ".env" ]; then
        print_warning ".env file already exists!"
        read -p "Do you want to overwrite it? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Initialization cancelled."
            exit 0
        fi
    fi

    cp .env.example .env
    print_success ".env file created from template"
    print_warning "Please edit .env and fill in your actual values!"
    echo ""
}

# Generate a new secret key base
generate_secret() {
    print_info "Generating new SECRET_KEY_BASE..."

    if ! command -v mix &> /dev/null; then
        print_error "Mix command not found. Make sure Elixir is installed."
        exit 1
    fi

    local secret=$(mix phx.gen.secret)
    echo ""
    print_success "Generated secret key:"
    echo "$secret"
    echo ""
    print_info "Add this to your .env file as SECRET_KEY_BASE"
}

# List all available environments
list_envs() {
    echo ""
    print_info "Available Environments:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    for file in .env.*; do
        if [ -f "$file" ] && [ "$file" != ".env.example" ] && [ "$file" != ".env.backup" ]; then
            local env_name=$(echo "$file" | sed 's/.env.//')
            local status=""

            # Check if this is the current environment
            if [ -f ".env" ]; then
                if diff -q "$file" ".env" > /dev/null 2>&1; then
                    status=" ${GREEN}(current)${NC}"
                fi
            fi

            echo -e "  • ${BLUE}${env_name}${NC}${status}"
        fi
    done

    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

# Show help
show_help() {
    cat << EOF

${BLUE}Wavve Backend Environment Manager${NC}

${GREEN}Usage:${NC}
  ./env_manager.sh [command] [options]

${GREEN}Commands:${NC}
  switch <env>    Switch to specified environment (dev, prod, staging)
  current         Show current environment configuration
  list            List all available environments
  init            Initialize .env from .env.example
  secret          Generate a new SECRET_KEY_BASE
  help            Show this help message

${GREEN}Examples:${NC}
  ./env_manager.sh switch dev
  ./env_manager.sh switch prod
  ./env_manager.sh current
  ./env_manager.sh secret

${GREEN}Quick Aliases (add to your shell):${NC}
  alias envdev='./env_manager.sh switch dev'
  alias envprod='./env_manager.sh switch prod'
  alias envstaging='./env_manager.sh switch staging'

${YELLOW}Note:${NC} Remember to run 'mix deps.get' after switching environments if needed.

EOF
}

# Main script logic
case "${1:-}" in
    switch)
        if [ -z "${2:-}" ]; then
            print_error "Please specify an environment: dev, prod, or staging"
            exit 1
        fi
        switch_env "$2"
        ;;
    current)
        show_current_env
        ;;
    list)
        list_envs
        ;;
    init)
        init_env
        ;;
    secret)
        generate_secret
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        if [ -n "${1:-}" ]; then
            print_error "Unknown command: $1"
        fi
        show_help
        exit 1
        ;;
esac

exit 0
