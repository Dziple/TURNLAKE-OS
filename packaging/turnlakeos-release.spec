Epoch:          1
Name:           turnlakeos-release
Version:        10.3
Release:        1%{?dist}
Summary:        TurnLakeOS release files and system identity

License:        GPL-2.0-or-later
URL:            https://turnlakeos.org/
BuildArch:      noarch

Source0:        MANIFESTO.md
Source1:        macros.dist
Source2:        50-redhat.conf
Source3:        85-display-manager.preset
Source4:        90-default.preset
Source5:        99-default-disable.preset
Source6:        90-default-user.preset
Source7:        99-default-user-disable.preset

Provides:       base-module(platform:el10)
Provides:       centos-release = 1:%{version}-%{release}
Provides:       centos-release-eula = 1:%{version}-%{release}
Provides:       redhat-release = 1:%{version}-%{release}
Provides:       redhat-release-eula = 1:%{version}-%{release}
Provides:       rocky-release = 10.3-1.0.el10
Provides:       rocky-release = 1:%{version}-%{release}
Provides:       rocky-release-eula = 1:%{version}-%{release}
Provides:       system-release = 1:%{version}-%{release}
Provides:       system-release(releasever) = 10
Provides:       system-release(releasever_major) = 10
Provides:       system-release(releasever_minor) = 3

Obsoletes:      rocky-release < 1:99
Conflicts:      rocky-release
Requires:       rocky-repos(10)

%description
TurnLakeOS 10.3 (Night Action) system release identification, DNF releasever
pinning, EL10 RPM macros, sysctl baseline, and systemd presets.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}%{_sysconfdir}/dnf/vars \
         %{buildroot}%{_sysconfdir}/issue.d \
         %{buildroot}%{_prefix}/lib/rpm/macros.d \
         %{buildroot}%{_prefix}/lib/sysctl.d \
         %{buildroot}%{_prefix}/lib/systemd/system-preset \
         %{buildroot}%{_prefix}/lib/systemd/user-preset

cat << 'EOF' > %{buildroot}%{_prefix}/lib/os-release
NAME="TurnLakeOS"
VERSION="10.3 (Night Action)"
ID="turnlakeos"
ID_LIKE="rhel centos fedora"
VERSION_ID="10.3"
PLATFORM_ID="platform:el10"
PRETTY_NAME="TurnLakeOS 10.3 (Night Action)"
ANSI_COLOR="0;36"
LOGO="turnlakeos-logo"
CPE_NAME="cpe:/o:turnlakeos:turnlakeos:10.3:GA"
HOME_URL="https://turnlakeos.org/"
DOCUMENTATION_URL="https://turnlakeos.org/"
SUPPORT_URL="https://turnlakeos.org/"
BUG_REPORT_URL="https://github.com/Dziple/TURNLAKE-OS/issues"
REDHAT_BUGZILLA_PRODUCT="TurnLakeOS"
REDHAT_BUGZILLA_PRODUCT_VERSION=10.3
REDHAT_SUPPORT_PRODUCT="TurnLakeOS"
REDHAT_SUPPORT_PRODUCT_VERSION=10.3
EOF

ln -s ../usr/lib/os-release %{buildroot}%{_sysconfdir}/os-release
echo "TurnLakeOS release 10.3 (Night Action)" > %{buildroot}%{_sysconfdir}/turnlakeos-release
ln -s turnlakeos-release %{buildroot}%{_sysconfdir}/system-release
ln -s turnlakeos-release %{buildroot}%{_sysconfdir}/redhat-release
ln -s turnlakeos-release %{buildroot}%{_sysconfdir}/rocky-release
echo "cpe:/o:turnlakeos:turnlakeos:10.3:GA" > %{buildroot}%{_sysconfdir}/system-release-cpe
printf 'TurnLakeOS 10.3 (Night Action) (\\l)\n\n' > %{buildroot}%{_sysconfdir}/issue
printf 'TurnLakeOS 10.3 (Night Action)\n' > %{buildroot}%{_sysconfdir}/issue.net
echo "10" > %{buildroot}%{_sysconfdir}/dnf/vars/releasever

install -p -m 0644 %{SOURCE0} %{buildroot}%{_sysconfdir}/manifesto
install -p -m 0644 %{SOURCE1} %{buildroot}%{_prefix}/lib/rpm/macros.d/macros.dist
install -p -m 0644 %{SOURCE2} %{buildroot}%{_prefix}/lib/sysctl.d/50-redhat.conf
install -p -m 0644 %{SOURCE3} %{buildroot}%{_prefix}/lib/systemd/system-preset/85-display-manager.preset
install -p -m 0644 %{SOURCE4} %{buildroot}%{_prefix}/lib/systemd/system-preset/90-default.preset
install -p -m 0644 %{SOURCE5} %{buildroot}%{_prefix}/lib/systemd/system-preset/99-default-disable.preset
install -p -m 0644 %{SOURCE6} %{buildroot}%{_prefix}/lib/systemd/user-preset/90-default-user.preset
install -p -m 0644 %{SOURCE7} %{buildroot}%{_prefix}/lib/systemd/user-preset/99-default-disable.preset

%files
%{_prefix}/lib/os-release
%{_sysconfdir}/os-release
%{_sysconfdir}/turnlakeos-release
%{_sysconfdir}/system-release
%{_sysconfdir}/redhat-release
%{_sysconfdir}/rocky-release
%{_sysconfdir}/system-release-cpe
%config(noreplace) %{_sysconfdir}/issue
%config(noreplace) %{_sysconfdir}/issue.net
%dir %{_sysconfdir}/issue.d
%{_sysconfdir}/dnf/vars/releasever
%{_sysconfdir}/manifesto
%{_prefix}/lib/rpm/macros.d/macros.dist
%{_prefix}/lib/sysctl.d/50-redhat.conf
%{_prefix}/lib/systemd/system-preset/85-display-manager.preset
%{_prefix}/lib/systemd/system-preset/90-default.preset
%{_prefix}/lib/systemd/system-preset/99-default-disable.preset
%{_prefix}/lib/systemd/user-preset/90-default-user.preset
%{_prefix}/lib/systemd/user-preset/99-default-disable.preset
