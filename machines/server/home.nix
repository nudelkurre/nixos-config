{
    pkgs,
    lib,
    config,
    osConfig,
    sharedSettings,
    ...
}:
{
    home = {
        file = {
            container = {
                source = pkgs.writeShellScript "pokemon-dl" ''
                    container() {
                        docker_compose_path="/nfs/docker/compose"
                        compose_stacks=$(find $docker_compose_path -maxdepth 1 -mindepth 1 -type d ! -name '.*' | sort)
                        if [[ "$1" == "prune" ]]; then
                            docker system prune -af
                        elif [[ "$1" == "ps" ]]; then
                            docker ps -a
                        elif [[ "$1" == "edit" ]]; then
                            nano "$docker_compose_path/$2/docker-compose.yaml"
                        elif [[ "$1" == "edit-env" ]]; then
                            nano "$docker_compose_path/$2/.env"
                        elif [[ "$2" == "all" ]]; then
                            if [[ "$1" == "up" ]]; then
                                for i in $compose_stacks; do
                                    docker compose -f "$i/docker-compose.yaml" pull && docker compose -f "$i/docker-compose.yaml" down --remove-orphans && docker compose -f "$i/docker-compose.yaml" up -d
                                done
                            elif [[ "$1" == "down" ]]; then
                                for i in $compose_stacks; do
                                    docker compose -f "$i/docker-compose.yaml" down
                                done
                            else
                                echo "Invalid argument"
                            fi
                        elif [[ "$(echo $compose_stacks | grep $(echo $2) || false)" ]]; then
                            if [[ "$1" == "up" ]]; then
                                docker compose -f "$docker_compose_path/$2/docker-compose.yaml" pull && docker compose -f "$docker_compose_path/$2/docker-compose.yaml" down --remove-orphans && docker compose -f "$docker_compose_path/$2/docker-compose.yaml" up -d
                            elif [[ "$1" == "down" ]]; then
                                docker compose -f "$docker_compose_path/$2/docker-compose.yaml" down
                            elif [[ "$1" == "ps" ]]; then
                                docker compose -f "$docker_compose_path/$2/docker-compose.yaml" ps
                            else
                                echo "Invalid argument"
                            fi
                        elif [[ "$1" == "update" || "$1" == "up" ]]; then
                            docker compose pull && docker compose down --remove-orphans && docker compose up -d
                        elif [[ "$1" == "down" ]]; then
                            docker compose down
                        else
                            echo "Need to enter arguments (up/update, down, prune or ps)"
                            echo "up or update downloads new image, stop the containers and start the container with the new image"
                            echo "down stop the containers in the compose stack"
                            echo "prune deletes all unused images"
                            echo "ps show status of all containers in the compose stack"
                        fi
                    }
                '';
                target = "${config.home.homeDirectory}/.local/bin/container";
            };
            container_zsh_completion = {
                text = ''
                    #compdef container

                    _container() {
                    local first dir
                    local -a opts composes

                    opts=(up down prune ps edit edit-env)

                    # Collect visible subdirectory names.
                    for dir in /nfs/docker/compose/*(/N); do
                        composes+=("''${dir:t}")
                    done

                    if (( CURRENT == 2 )); then
                        compadd -- $opts
                    elif (( CURRENT == 3 )); then
                        first=$words[2]

                        if [[ $first == up || $first == down ]]; then
                        compadd -- $composes all
                        elif [[ $first == edit || $first == edit-env ]]; then
                        compadd -- $composes
                        fi
                    fi
                    }

                    compdef _container container
                '';
                target = "${config.programs.zsh.dotDir}/completions/_container";
            };
        };
        homeDirectory = "/home/${sharedSettings.userName}";
        stateVersion = "23.05";
        username = "${sharedSettings.userName}";
    };

    nix = {
        gc = {
            automatic = osConfig.nix.gc.automatic;
            dates = osConfig.nix.gc.dates;
            options = osConfig.nix.gc.options;
        };
    };

    programs = {
        zsh = {
            initContent =
                let
                    completions = lib.mkOrder 500 ''
                        fpath=(${config.programs.zsh.dotDir}/completions/ $fpath)
                    '';
                    sourceScripts = lib.mkOrder 1500 ''
                        source ${config.home.file.container.target}
                    '';
                in
                lib.mkMerge [
                    completions
                    sourceScripts
                ];
        };
    };

    xdg = {
        binHome = "${config.home.homeDirectory}/.local/bin";
        enable = true;
        localBinInPath = true;
        userDirs = {
            createDirectories = true;
            enable = true;
            setSessionVariables = false;
        };
    };
}
