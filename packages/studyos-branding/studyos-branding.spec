Name:           studyos-branding
Version:        0.1.0
Release:        1
Summary:        StudyOS wallpaper and desktop defaults
# Replace once the project licence is chosen.
License:        LicenseRef-TBD
BuildArch:      noarch
Source0:        metadata.json
Source1:        wallpaper.png
Source2:        studyos-wallpaper.js

%description
Placeholder StudyOS wallpaper, applied once to each new Plasma desktop.

%install
wp=%{buildroot}/usr/share/wallpapers/StudyOS
install -Dpm0644 %{SOURCE0} $wp/metadata.json
install -Dpm0644 %{SOURCE1} $wp/contents/images/1920x1080.png
install -Dpm0644 %{SOURCE2} %{buildroot}/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/studyos-wallpaper.js

%files
/usr/share/wallpapers/StudyOS
/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/studyos-wallpaper.js
