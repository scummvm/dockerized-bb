PKG             := rapidjson
$(PKG)_WEBSITE  := https://github.com/Tencent/rapidjson
$(PKG)_IGNORE   := 
$(PKG)_VERSION  := 297637b
$(PKG)_GH_CONF  := Tencent/rapidjson/branches/master
$(PKG)_CHECKSUM := 31d3faf312f18926dc60c2b2e408c2e59a70848c01650bf92c534a8bb39b1c26
$(PKG)_DEPS     := cc

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && '$(TARGET)-cmake' '$(SOURCE_DIR)' \
	-DRAPIDJSON_BUILD_DOC=OFF \
	-DRAPIDJSON_BUILD_EXAMPLES=OFF \
	-DRAPIDJSON_BUILD_TESTS=OFF \
	-DCMAKE_INSTALL_PREFIX='$(PREFIX)/$(TARGET)'

    $(MAKE) -C '$(BUILD_DIR)' -j 1 install
endef
