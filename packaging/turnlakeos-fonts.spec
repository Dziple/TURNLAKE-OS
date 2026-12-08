Name:           turnlakeos-fonts
Version:        1.0
Release:        1%{?dist}
Summary:        TurnLakeOS Space Grotesk and Share Tech typography

License:        OFL-1.1
URL:            https://turnlakeos.org/
BuildArch:      noarch

Source0:        SpaceGrotesk.ttf
Source1:        ShareTechMono-Regular.ttf
Source2:        ShareTech-Regular.ttf
Source3:        OFL.txt

Requires:       fontconfig

%description
Vendored SIL Open Font License fonts (Space Grotesk, Share Tech, and
Share Tech Mono) used by TurnLakeOS KDE Plasma, Konsole, and tools.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}%{_datadir}/fonts/turnlakeos \
         %{buildroot}%{_licensedir}/%{name}
install -p -m 0644 %{SOURCE0} %{buildroot}%{_datadir}/fonts/turnlakeos/SpaceGrotesk.ttf
install -p -m 0644 %{SOURCE1} %{buildroot}%{_datadir}/fonts/turnlakeos/ShareTechMono-Regular.ttf
install -p -m 0644 %{SOURCE2} %{buildroot}%{_datadir}/fonts/turnlakeos/ShareTech-Regular.ttf
install -p -m 0644 %{SOURCE3} %{buildroot}%{_licensedir}/%{name}/OFL.txt

%post
fc-cache -f %{_datadir}/fonts/turnlakeos >/dev/null 2>&1 || :

%postun
fc-cache -f >/dev/null 2>&1 || :

%files
%license %{_licensedir}/%{name}/OFL.txt
%{_datadir}/fonts/turnlakeos/*.ttf
