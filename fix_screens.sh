#!/bin/bash
# Matar portales viejos
killall -9 xdg-desktop-portal-hyprland
killall -9 xdg-desktop-portal
sleep 1
# Iniciar portal de Hyprland
/usr/lib/xdg-desktop-portal-hyprland &
sleep 2
# Iniciar portal general
/usr/lib/xdg-desktop-portal &