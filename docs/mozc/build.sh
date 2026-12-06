# The image is based on Ubuntu 22.04. The mozc built there also runs on Ubuntu 24.04.
docker build --rm --tag mozc_ubuntu22.04 .

# Remove a container left by an earlier run that stopped before `docker rm`, so that `docker create` does not fail on the name
docker rm -f mozc_build 2>/dev/null || true

docker create --interactive --tty --name mozc_build mozc_ubuntu22.04

docker start mozc_build

docker exec mozc_build bazel build package --config oss_linux -c opt

docker cp mozc_build:/home/mozc_builder/work/mozc/src/bazel-bin/unix/mozc.zip .

# Kill and remove the container, so that the next `docker create` does not fail on the name
docker rm -f mozc_build

# libqt6widgets6t64 was libqt6widgets6 in ubuntu22
sudo apt install mozc-utils-gui emacs-mozc-bin libqt6widgets6t64 qt6-wayland qt6-qpa-plugins

ibus exit

# Overwrite the files of the apt packages under /usr
sudo unzip mozc.zip -d /tmp/
sudo cp -r /tmp/usr/ /

# Keep apt from restoring the overwritten files. Undo with `sudo apt-mark unhold ...`
sudo apt-mark hold ibus-mozc mozc-server mozc-utils-gui emacs-mozc-bin

cp -i ibus_config.textproto ~/.config/mozc/ibus_config.textproto

ibus write-cache
