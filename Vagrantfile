# Set DEVBOX_BOX_URL to your GitHub Release asset URL (or local .box path) before running `vagrant up --provider=hyperv`.
Vagrant.configure("2") do |config|
  distro = ENV.fetch("DEVBOX_DISTRO", "ubuntu-24.04")
  config.vm.box = "devbox-#{distro}-hyperv"
  config.vm.box_url = ENV["DEVBOX_BOX_URL"] if ENV["DEVBOX_BOX_URL"] && !ENV["DEVBOX_BOX_URL"].empty?

  config.vm.provider "hyperv" do |hv|
    hv.memory = 2048
    hv.cpus = 2
    hv.ip_address_timeout = 240
  end

  config.vm.provision "shell", inline: <<-SHELL
    set -euo pipefail
    if ! command -v podman >/dev/null 2>&1; then
      sudo apt-get update
      sudo DEBIAN_FRONTEND=noninteractive apt-get install -y podman
    fi
    podman --version
  SHELL
end
