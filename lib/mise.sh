#!/usr/bin/env bash
# Installation de mise (gestionnaire de runtimes) et Node.js

# Versions épinglées (changer ici pour mettre à jour tous les PC)
NODE_VERSION="24.14.0"

MISE_KEYRING=/etc/apt/keyrings/mise-archive-keyring.asc
MISE_SOURCE=/etc/apt/sources.list.d/mise.list
MISE_SHIMS="$HOME/.local/share/mise/shims"

install_mise_bin() {
    log_header "mise"

    if command -v mise &>/dev/null; then
        log_info "mise déjà installé ($(mise --version))"
    elif [[ "$DRY_RUN" == true ]]; then
        log_dry "Installation de mise via le dépôt apt mise.jdx.dev (ou pacman)"
        return
    elif command -v apt &>/dev/null; then
        log_info "Configuration du dépôt apt mise..."
        sudo install -dm 755 /etc/apt/keyrings
        curl -fsSL https://mise.jdx.dev/gpg-key.pub | sudo tee "$MISE_KEYRING" >/dev/null
        echo "deb [signed-by=$MISE_KEYRING] https://mise.jdx.dev/deb stable main" | sudo tee "$MISE_SOURCE" >/dev/null
        sudo apt update -qq && sudo apt install -y mise || { log_error "Installation de mise échouée"; return 1; }
        log_success "mise installé ($(mise --version))"
    elif command -v pacman &>/dev/null; then
        sudo pacman -S --needed --noconfirm mise || { log_error "Installation de mise échouée"; return 1; }
        log_success "mise installé ($(mise --version))"
    else
        log_error "Système non reconnu, installer mise manuellement: https://mise.jdx.dev"
        return 1
    fi

    # Disponible immédiatement pour la suite du script
    export PATH="$MISE_SHIMS:$PATH"
}

install_node_via_mise() {
    log_header "Node.js (via mise)"

    if ! command -v mise &>/dev/null; then
        log_warning "mise non disponible, skip de Node.js"
        return 0
    fi

    if [[ "$(mise current node 2>/dev/null)" == "$NODE_VERSION" ]]; then
        log_info "Node.js ${NODE_VERSION} déjà installé"
        return
    fi

    if [[ "$DRY_RUN" == true ]]; then
        log_dry "mise use -g node@${NODE_VERSION}"
        return
    fi

    log_info "Installation de Node.js ${NODE_VERSION}..."
    mise use -g "node@${NODE_VERSION}" \
        && log_success "Node.js installé: $(mise exec -- node --version) (npm $(mise exec -- npm --version))" \
        || log_warning "Installation Node.js échouée"
}
