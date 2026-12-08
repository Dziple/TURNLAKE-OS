# POSIX-safe interactive terminal banner for /etc/profile.d/
case $- in
  *i*)
    if [ "$(id -u)" -eq 0 ]; then
      CLEARANCE=5
    else
      CLEARANCE=4
    fi
    printf '\033[38;2;102;252;241m\n'
    cat << 'ART'
       //\\\
      /// \\\
     ///   \\\
    ///     \\\
===///=======\\\===  TURNLAKE · OS  //  TL-OS-882-INIT
ART
    printf '%s' '  ///         \\\'
    printf '    STATUS: SECURE  |  CLEARANCE: LEVEL %s\n' "$CLEARANCE"
    printf '%s\n' ' ///           \\\   "Secure the perimeter."'
    printf '\033[0m\n'
    ;;
esac
