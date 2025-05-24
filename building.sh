pacman -Syu

pacman -S --needed base-devel git intltool po4a
pacman -S --needed mingw-w64-clang-x86_64-{cc,cmake,gcc-libs,ninja,omp}
pacman -S --needed mingw-w64-clang-x86_64-{libxslt,python-jsonschema,curl,drmingw,exiv2,gettext,gmic,graphicsmagick,gtk3,icu,imath,iso-codes,lcms2,lensfun,libavif,libgphoto2,libheif,libjpeg-turbo,libjxl,libpng,libraw,librsvg,libsecret,libtiff,libwebp,libxml2,lua,openexr,openjpeg2,osm-gps-map,portmidi,pugixml,SDL2,sqlite3,webp-pixbuf-loader,zlib,imagemagick}
pacman -S --needed mingw-w64-clang-x86_64-nsis

lensfun-update-data

git submodule init


git checkout darktable-5.0.x
git checkout release-5.0.0
git checkout release-5.0.1
git checkout nightly
git checkout master

git submodule update


./build.sh --prefix /opt/darktable-5.0.x --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.x --clean-build --force --enable-graphicsmagick --disable-imagemagick
./build.sh --prefix /opt/darktable-5.0.x-im --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.x-im --clean-build --force --enable-imagemagick --disable-graphicsmagick
./build.sh --prefix /opt/darktable-5.0.x-nolua --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.x-nolua --clean-build --force --disable-lua
./build.sh --prefix /opt/darktable-5.0.x-nolib --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.x-nolib --clean-build --force --disable-kwallet --disable-jxl --disable-libsecret --disable-lua --disable-map --disable-opencl --disable-openexr --disable-unity --disable-camera --disable-webp --disable-imagemagick --disable-graphicsmagick

./build.sh --prefix /opt/darktable-5.0.0 --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.0 --clean-build --force --enable-graphicsmagick --disable-imagemagick
./build.sh --prefix /opt/darktable-5.0.0-im --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.0-im --clean-build --force --enable-imagemagick --disable-graphicsmagick
./build.sh --prefix /opt/darktable-5.0.0-nolua --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.0-nolua --clean-build --force --disable-lua

./build.sh --prefix /opt/darktable-5.0.1 --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.1 --clean-build --force --enable-graphicsmagick --disable-imagemagick
./build.sh --prefix /opt/darktable-5.0.1-release --build-type Release --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.1-release --clean-build --force --enable-graphicsmagick --disable-imagemagick
./build.sh --prefix /opt/darktable-5.0.1-im --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.1-im --clean-build --force --enable-imagemagick --disable-graphicsmagick
./build.sh --prefix /opt/darktable-5.0.1-nolua --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.1-nolua --clean-build --force --disable-lua

./build.sh --prefix /opt/darktable-nightly-2025-05-21 --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-nightly-2025-05-21 --clean-build --force --enable-graphicsmagick --disable-imagemagick
./build.sh --prefix /opt/darktable-nightly-2025-05-21-im --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-nightly-2025-05-21-im --clean-build --force --enable-imagemagick --disable-graphicsmagick
./build.sh --prefix /opt/darktable-nightly-2025-05-21-nolua --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-nightly-2025-05-21-nolua --clean-build --force --disable-lua

./build.sh --prefix /opt/darktable-master-2025-05-21 --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-master-2025-05-21 --clean-build --force --enable-graphicsmagick --disable-imagemagick
./build.sh --prefix /opt/darktable-master-2025-05-21-im --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-master-2025-05-21-im --clean-build --force --enable-imagemagick --disable-graphicsmagick
./build.sh --prefix /opt/darktable-master-2025-05-21-nolua --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-master-2025-05-21-nolua --clean-build --force --disable-lua


./build.sh --prefix /opt/darktable-5.0.1-self-compiled --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.1-self-compiled --clean-build --force
./build.sh --prefix /opt/darktable-5.0.1-self-compiled-modified --build-type Debug --install --build-generator Ninja --build-dir /c/Users/Chris/Documents/Projects/darktable/build-5.0.1-self-compiled-modified --clean-build --force
