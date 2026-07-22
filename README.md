# n8n droplet

NixOS config for https://n8n.atypicalcompany.com.

## Provisioning a new droplet

### 1. Import the image

```sh
RELEASE="v20260504"
IMAGE_URL="https://github.com/adampoit/nixos-digitalocean/releases/download/${RELEASE}/nixos-digitalocean-base-${RELEASE}.qcow2.gz"

doctl compute image create "nixos-do-base-${RELEASE}" \
  --region sfo3 \
  --image-distribution Unknown \
  --image-url "$IMAGE_URL"
```

Wait for the image to become available (typically 5–15 minutes):

```sh
doctl compute image list-user --output json | \
  jq '.[] | select(.name | contains("nixos-do-base")) | {id, name, status, regions}'
```

### 2. Create a droplet

You must use an SSH key. Custom images do not support password reset via
the control panel.

```sh
IMAGE_ID=$(doctl compute image list-user --output json | \
  jq -r ".[] | select(.name == \"nixos-do-base-${RELEASE}\") | .id")

doctl compute droplet create my-nixos-droplet \
  --region sfo3 \
  --size s-1vcpu-1gb \
  --image "$IMAGE_ID" \
  --ssh-keys "$SSH_KEY_ID" \
  --wait
```

## Deploy

```sh
nix run github:serokell/deploy-rs -- --skip-checks .#my-droplet
```

## Updating n8n

n8n comes from nixpkgs, so bump its pinned nixpkgs and redeploy:

```sh
nix flake update nixos-digitalocean/nixpkgs
nix run github:serokell/deploy-rs -- --skip-checks .#my-droplet
```

Heads-up: n8n is unfree in nixpkgs, so there are no cache.nixos.org
binaries — the droplet compiles it from source, which takes ~35 minutes
per version bump.
