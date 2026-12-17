# ---- Package info (change these) ----
TITLE      := My Homebrew
VERSION    := 01.00
TITLE_ID   := MYHB00001
CONTENT_ID := IV0000-$(TITLE_ID)_00-MYHOMEBREW000000

# ---- Toolchain ----
TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
BIN       := $(TOOLCHAIN)/bin/linux
BUILD     := build
PKGDIR    := pkg

CXX := clang++
LD  := ld.lld

LIBS := -lc -lkernel -lc++

CFLAGS   := --target=x86_64-pc-freebsd12-elf -fPIC -funwind-tables -c -isysroot $(TOOLCHAIN) -isystem $(TOOLCHAIN)/include
CXXFLAGS := $(CFLAGS) -isystem $(TOOLCHAIN)/include/c++/v1 -std=c++17
LDFLAGS  := -m elf_x86_64 -pie --script $(TOOLCHAIN)/link.x --eh-frame-hdr -L$(TOOLCHAIN)/lib $(LIBS) $(TOOLCHAIN)/lib/crt1.o

SRCS := $(wildcard src/*.cpp)
OBJS := $(patsubst src/%.cpp,$(BUILD)/%.o,$(SRCS))

all: $(CONTENT_ID).pkg

$(BUILD)/%.o: src/%.cpp
	@mkdir -p $(BUILD)
	$(CXX) $(CXXFLAGS) -o $@ $<

$(BUILD)/app.elf: $(OBJS)
	$(LD) $(OBJS) -o $@ $(LDFLAGS)

$(PKGDIR)/eboot.bin: $(BUILD)/app.elf
	$(BIN)/create-fself -in=$< --out=$(BUILD)/app.oelf --eboot "$@" --paid 0x3800000000000011

$(PKGDIR)/sce_sys/param.sfo: Makefile
	@mkdir -p $(PKGDIR)/sce_sys
	$(BIN)/PkgTool.Core sfo_new $@
	$(BIN)/PkgTool.Core sfo_setentry $@ APP_TYPE --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ APP_VER --type Utf8 --maxsize 8 --value '$(VERSION)'
	$(BIN)/PkgTool.Core sfo_setentry $@ ATTRIBUTE --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ CATEGORY --type Utf8 --maxsize 4 --value 'gd'
	$(BIN)/PkgTool.Core sfo_setentry $@ CONTENT_ID --type Utf8 --maxsize 48 --value '$(CONTENT_ID)'
	$(BIN)/PkgTool.Core sfo_setentry $@ DOWNLOAD_DATA_SIZE --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ SYSTEM_VER --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ TITLE --type Utf8 --maxsize 128 --value '$(TITLE)'
	$(BIN)/PkgTool.Core sfo_setentry $@ TITLE_ID --type Utf8 --maxsize 12 --value '$(TITLE_ID)'
	$(BIN)/PkgTool.Core sfo_setentry $@ VERSION --type Utf8 --maxsize 8 --value '$(VERSION)'

$(PKGDIR)/pkg.gp4: $(PKGDIR)/eboot.bin $(PKGDIR)/sce_sys/param.sfo $(PKGDIR)/sce_sys/icon0.png $(PKGDIR)/sce_module/libc.prx $(PKGDIR)/sce_module/libSceFios2.prx
	cd $(PKGDIR) && $(BIN)/create-gp4 -out pkg.gp4 --content-id=$(CONTENT_ID) --files "eboot.bin sce_sys/param.sfo sce_sys/icon0.png sce_module/libc.prx sce_module/libSceFios2.prx"

$(CONTENT_ID).pkg: $(PKGDIR)/pkg.gp4
	cd $(PKGDIR) && $(BIN)/PkgTool.Core pkg_build pkg.gp4 $(CURDIR)

clean:
	rm -rf $(BUILD) $(PKGDIR)/eboot.bin $(PKGDIR)/pkg.gp4 $(PKGDIR)/sce_sys/param.sfo *.pkg

.PHONY: all clean
