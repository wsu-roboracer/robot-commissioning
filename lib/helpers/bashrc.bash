##!/usr/bin/env bash
# /lib/helpers/bashrc.bash — reusable helper for adding lines to the a ~/.bashrc

bashrc_adder() {
        grep -qxF "$@" ~/.bashrc || echo "$@" >> ~/.bashrc
        source ~/.bashrc
}