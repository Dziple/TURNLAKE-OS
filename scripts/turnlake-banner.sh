# POSIX-safe interactive terminal banner for /etc/profile.d/
case $- in
  *i*)
    printf '\033[38;2;102;252;241m\n'
    cat << 'ART'
       //\\\
      /// \\\
     ///   \\\
    ///     \\\
===///=======\\\===  TURNLAKE · OS  //  TL-OS-882-INIT
  ///         \\\    STATUS: SECURE  |  CLEARANCE: LEVEL 5
 ///           \\\   "Secure the perimeter."
ART
    printf '\033[0m\n'
    ;;
esac
