# The watch app's build, adapted from the watch faces'. make help lists the targets and the
# variables. The companion (design/design.md §14 to §16) will have its own.
#
# CIQ_HOME and SDK_BIN are macOS defaults read from the SDK manager's own pointer, so they
# follow whichever SDK is selected there and no version is written down here; on Linux (CI), or
# for a pinned SDK, pass SDK_BIN=/path/to/sdk/bin.
## The SDK manager's directory: SDK_BIN's default, and the devices sideload knows
CIQ_HOME ?= $(HOME)/Library/Application Support/Garmin/ConnectIQ
# Trailing slashes are stripped in the shell: make's own text functions split on whitespace,
# which the macOS path contains.
## The Connect IQ SDK's bin directory, for every target that runs the SDK locally
SDK_BIN  ?= $(shell sed -e 's:/*$$::' "$(CIQ_HOME)/current-sdk.cfg" 2>/dev/null)/bin
# Beside the main checkout, resolved through git's common directory, which is the main
# checkout's .git from any worktree, where a plain ../ would point inside the repository.
MAIN_CHECKOUT := $(shell d=$$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) && dirname "$$d")
## The developer key every local build signs with
DEV_KEY  ?= $(if $(MAIN_CHECKOUT),$(MAIN_CHECKOUT),.)/../garmin-keys/developer_key
## The product to build for, one of the manifest's
DEVICE   ?= epix2pro47mm

# Which build. It picks the jungle, the manifest (and so the application id) and the output
# name, so the four never overwrite each other. The development build is the default, the one
# to sideload (design/design.md §20.2): a slip never builds the paid edition, and export refuses
# it. From the command line only: an EDITION exported in the shell would otherwise silently
# build another app.
## lite, the free edition; premium, the paid one; or dev, the development build
EDITION ?= dev
ifneq ($(findstring environment,$(origin EDITION)),)
  override EDITION := dev
endif
# Sauna Demo (#53, demo.jungle): Premium's screens on made-up data, a free app of its own with its
# own id and name, so it sits on a watch beside the others (design/design.md §20.2). DEMO=1 builds
# it in EDITION's place, for build, run, sideload, test and export, and EDITION is then demo, which
# names its jungle and its stamp's folder. From the command line only, as EDITION and as Ferrata
# Time's DEMO: one exported in the shell would quietly build, sideload or export the other app.
## 1 builds Sauna Demo, Premium's screens on made-up data, in EDITION's place
DEMO ?=
ifneq ($(findstring environment,$(origin DEMO)),)
  override DEMO :=
endif
ifeq ($(DEMO),1)
  ifeq ($(origin EDITION),command line)
    ifneq ($(EDITION),)
      $(error DEMO=1 builds Sauna Demo, an app of its own: drop EDITION=$(EDITION))
    endif
  endif
  override EDITION := demo
  MANIFEST := manifest-demo.xml
  APP := SaunaDemo
else ifneq ($(DEMO),)
  $(error DEMO is 1 or nothing, not "$(DEMO)")
else ifeq ($(EDITION),lite)
  MANIFEST := manifest.xml
  APP := SaunaApp
else ifeq ($(EDITION),premium)
  MANIFEST := manifest-premium.xml
  APP := SaunaAppPremium
else ifeq ($(EDITION),dev)
  MANIFEST := manifest-dev.xml
  APP := SaunaAppDev
else
  $(error EDITION must be lite, premium or dev, not "$(EDITION)"$(if $(filter demo,$(EDITION)),: Sauna Demo is DEMO=1))
endif
# The replay (replay.jungle): the development build with a recorded session in the sensors' place,
# for the simulator alone. From the command line only, as EDITION.
## 1 plays a recorded session instead of the sensors, in the simulator [with EDITION=dev]
REPLAY ?=
ifneq ($(findstring environment,$(origin REPLAY)),)
  override REPLAY :=
endif
ifeq ($(REPLAY),1)
  ifneq ($(EDITION),dev)
    $(error REPLAY=1 is the development build's, not EDITION=$(EDITION)'s)
  endif
endif
# The edition's jungle comes last, always: it appends its exclusions (monkey.jungle).
JUNGLES := monkey.jungle;$(if $(filter 1,$(REPLAY)),replay.jungle;)$(EDITION).jungle
OUTPUT  := $(APP)$(if $(filter 1,$(REPLAY)),-replay).prg
## 1 builds a release .prg, as export does: no debug information, comparable byte for byte
RELEASE ?=
# Held in a variable so that make -n does not run the sub-make.
SUBMAKE := $(MAKE)

# The edition's version, read from its manifest, the one record of it: MAJOR.MINOR.PATCH from
# exactly one <iq:application> tag, or nothing, which every build refuses.
override APP_VERSION = $(shell tr '\n\r\t' '   ' < "$(MANIFEST)" \
  | grep -oE '<iq:application[[:space:]][^>]*>' \
  | awk '{ tag = $$0 } END { if (NR == 1) print tag }' \
  | sed -nE 's/.*[[:space:]]version="((0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*))".*/\1/p')
## The directory export writes the bundle to
EXPORT_DIR ?= export
EXPORT = $(EXPORT_DIR)/$(APP)-$(APP_VERSION).iq
# monkeyc names the .prg files inside a bundle after the bundle, so it is built as <app>.iq
# here and renamed after.
EXPORT_STAGE = $(EXPORT_DIR)/.stage/$(APP)

# The store beta of the development build, Sauna Beta (#35): a separate Connect IQ app with an id
# of its own, so that the development build, with its Lite/Premium switch, is installed from the
# store, as one install for both editions. A bundle uploaded under another app's id publishes to
# that app at once (playbook, reference/store.md), so the beta id is in no manifest: it is kept
# here, the same for every upload, so that each updates the one beta app. tools/export-beta.sh puts
# it into a copy of the tree's manifest-dev.xml; export and check-manifests refuse a manifest that
# carries it, and check-dev-leak takes a bundle under it for the development build it is.
# override: neither the command line nor the environment can change it, so no other app's id
# (another face's beta, a public listing) can be exported as this beta and pass its own checks.
override BETA_ID := c13e1b06-8335-42bd-a2d4-82cfc33cdce8
# The version typed at the beta's next upload: X.Y.Z.N-beta, the development build's version and
# the count of its uploads so far plus one, from store/beta/uploads.txt (#39), since the store refuses
# a version it has already seen. The bundle is named by it, so that it cannot be taken for a store
# edition's bundle and says what to type: export/SaunaBeta-0.1.0.1-beta.iq. Worked out on first use
# and only then, so that no other target runs the tool, and only once (a recursive = alone would run
# it at every expansion). override: neither the command line nor the environment can set it, so no
# bundle is named for a version the log has not given.
override BETA_TYPED = $(eval override BETA_TYPED := $(shell python3 tools/beta_version.py "$(APP_VERSION)"))$(BETA_TYPED)
BETA_EXPORT = $(EXPORT_DIR)/SaunaBeta-$(BETA_TYPED).iq
# Never in a recipe's environment: a BETA_TYPED inherited from the environment would stay exported,
# and make would work it out for every target's commands.
unexport BETA_TYPED BETA_EXPORT
# The About page shows the version installed on the watch and the commit it was built from, and
# an app can read neither for itself. So every build first writes both into a string resource,
# which the edition's jungle puts after the fallbacks in resources/strings. The commit, not the
# day, so that a build is a function of its commit: the first seven hex digits of HEAD, with
# -dirty after it when the tree differs. safe.directory because CI's container jobs run as
# another user than the checkout's owner.
#
# APP_COMMIT can be given on the command line, so recipes read it from the environment and check
# its shape with case, which matches the whole value. The stamp is written beside its place and
# renamed into it, so that parallel recipes never compile a half-written one.
STAMP := $(EDITION)/resources-stamp/strings/stamp.xml
GIT := git -c safe.directory="$(CURDIR)"
APP_COMMIT := $(shell commit=$$($(GIT) rev-parse HEAD 2>/dev/null | cut -c1-7); \
  test -z "$$commit" || { test -z "$$($(GIT) status --porcelain 2>/dev/null)" && echo "$$commit" || \
  echo "$$commit-dirty"; })
export APP_COMMIT
# Spelt out: a range such as [a-f] matches capitals too in some locales, macOS's among them.
HEXDIGIT := [0123456789abcdef]
HEX := $(HEXDIGIT)$(HEXDIGIT)$(HEXDIGIT)$(HEXDIGIT)$(HEXDIGIT)$(HEXDIGIT)$(HEXDIGIT)
define stamp
@test -n "$(APP_VERSION)" || { echo "No MAJOR.MINOR.PATCH application version found in $(MANIFEST)."; exit 1; }
@test -n "$$APP_COMMIT" || { echo "No git commit to stamp into the About page: build from a git checkout."; exit 1; }
@case "$$APP_COMMIT" in $(HEX) | $(HEX)-dirty) ;; *) \
  echo "APP_COMMIT must be seven hex digits, with -dirty or not, not \"$$APP_COMMIT\"."; exit 1 ;; esac
@mkdir -p $(dir $(STAMP)) && printf '%s\n' \
  '<!-- Written by make before every build; see STAMP in the Makefile. -->' \
  '<resources>' \
  '    <string id="AppVersion">$(APP_VERSION)</string>' \
  "    <string id=\"AppCommit\">$$APP_COMMIT</string>" \
  '</resources>' > $(STAMP).$$$$ && mv -f $(STAMP).$$$$ $(STAMP)
endef

MONKEYC   = "$(SDK_BIN)/monkeyc"
MONKEYDO  = "$(SDK_BIN)/monkeydo"
CONNECTIQ = "$(SDK_BIN)/connectiq"

# Checked in the recipes, not at parse time, so clean, check and help work without an SDK.
define require_sdk
@test -x "$(SDK_BIN)/monkeyc" || { \
  echo "Connect IQ SDK not found at \"$(SDK_BIN)\"."; \
  echo "Open the SDK manager and select an SDK, or override:"; \
  echo "  make $@ SDK_BIN=/path/to/sdk/bin"; \
  exit 1; }
endef

define require_key
@test -f "$(DEV_KEY)" || { \
  echo "No developer key at \"$(DEV_KEY)\"."; \
  echo "Pass its path:  make $@ DEV_KEY=/path/to/developer_key"; \
  exit 1; }
endef

# The programs are made from programs/*.json, and a build must not ship stale ones.
define require_programs
@python3 tools/make-programs.py --check >/dev/null || { \
  echo "The built-in programs are out of date or invalid: run make check-programs."; exit 1; }
endef

# -w: warn, -y: private key, -d: device, -f: jungle files, -o: output. export packages every
# product in the manifest (-e, no -d) and strips debug information (-r).
BUILD_FLAGS  := -w -y "$(DEV_KEY)" -d $(DEVICE) -f "$(JUNGLES)" $(if $(RELEASE),-r,)
TEST_FLAGS   := -w -y "$(DEV_KEY)" -d $(DEVICE) -f "$(JUNGLES)" --unit-test
# EXPORT_OPTS is shared with tools/export-beta.sh, which runs monkeyc for make beta.
EXPORT_OPTS  := -e -r -w
EXPORT_FLAGS := $(EXPORT_OPTS) -y "$(DEV_KEY)" -f "$(JUNGLES)"

.PHONY: all build sim run test sideload export beta fonts font-sources check-fonts icons check-icons logo check-logo \
        screens mip check-mip check-palettes rated check-rated programs check-programs check-settings replay golden check-golden \
        check check-manifests test-manifests check-lite check-dev-leak check-store test-dev-leak test-beta-version check-release test-release test-sideload \
        check-ttf2bmp check-garmin-font-scaler check-garmin-graphics-generator check-ghg clean help check-help \
        page check-page test-page-watch check-published test-published pictures check-pictures test-pictures

## The default: build [DEVICE EDITION DEMO DEV_KEY]
all: build

## Build the .prg for DEVICE and EDITION, or Sauna Demo [DEVICE EDITION DEMO DEV_KEY RELEASE]
build:
	$(require_sdk)
	$(require_key)
	$(require_programs)
	$(stamp)
	@echo "Building $(if $(filter 1,$(DEMO)),Sauna Demo,$(EDITION)) for $(DEVICE)..."
	@$(MONKEYC) $(BUILD_FLAGS) -o $(OUTPUT)
	@echo "Build complete: $(OUTPUT)"

# The simulator is shared with other sessions: one that answers is used, whoever started it;
# one is started only when none answers; none is ever stopped here (tools/sim.sh).
## Start the simulator unless one answers on ports 1234 to 1238
sim:
	$(require_sdk)
	@tools/sim.sh start $(CONNECTIQ)

## Build and load into the simulator (stays attached; Ctrl-C to stop) [DEVICE EDITION DEMO DEV_KEY]
run: build sim
	@$(MONKEYDO) $(OUTPUT) $(DEVICE)

# monkeydo exits 1 whether the suite passes or fails, so its status carries nothing: the summary
# line in the first column, "PASSED (passed=N, ...)", is the signal. The output is streamed
# through tee, so a slow run shows where it is. One edition at a time: there is one simulator.
## Run the (:test) functions in the simulator [DEVICE EDITION DEMO DEV_KEY]
test:
	$(require_sdk)
	$(require_key)
	$(require_programs)
	$(stamp)
	@echo "Running the $(if $(filter 1,$(DEMO)),Sauna Demo,$(EDITION)) unit tests on $(DEVICE)..."
	@mkdir -p gen
	@$(MONKEYC) $(TEST_FLAGS) -o test_build.prg
	@$(SUBMAKE) --no-print-directory sim
	@$(MONKEYDO) test_build.prg $(DEVICE) -t 2>&1 | tee gen/test.log; \
	  grep -qE '^PASSED \(' gen/test.log || { echo "Unit tests did not report PASSED."; exit 1; }

# make sideload does not give up on a watch that is slow to show up: one just plugged in or
# restarted can take tens of seconds to offer MTP, and the first access can fail.
## Seconds sideload waits for a watch to appear
WAIT    ?= 300
## Seconds between sideload's looks for a watch
EVERY   ?= 5
## Attempts at detecting the watch, and at installing
TRIES   ?= 6
## Seconds before the second attempt, doubled each time
BACKOFF ?= 5

# The device is read off the watch rather than assumed: a .prg built for another product
# installs without complaint and fails once the watch runs it. An explicit DEVICE must be the
# watch identified, or, if the watch answers but cannot be identified, is built for as asked.
## Build for the connected watch, or for DEVICE if it cannot be identified, and copy it over USB, retrying with backoff (MTP; brew install libmtp) [DEVICE EDITION DEMO DEV_KEY WAIT EVERY TRIES BACKOFF CIQ_HOME]
sideload:
	@test "$(REPLAY)" != 1 || { echo "The replay is for the simulator: it would show a made-up heart rate on a watch."; exit 1; }
	$(require_sdk)
	$(require_key)
	@tools/sideload.sh wait "$(WAIT)" "$(EVERY)" || exit 1
	@n=1; gap=$(BACKOFF); asked=; test "$(origin DEVICE)" = file || asked="$(DEVICE)"; \
	while :; do \
	  watch=$$(CIQ_HOME="$(CIQ_HOME)" tools/sideload.sh detect) && rc=0 || rc=$$?; \
	  test $$rc -ne 0 || break; \
	  if [ $$rc -ne 2 ] && [ -n "$$asked" ]; then watch=; break; fi; \
	  test $$n -lt $(TRIES) || { echo "The watch did not answer after $(TRIES) attempts."; exit 1; }; \
	  echo "Detect attempt $$n of $(TRIES) failed; trying again in $${gap}s."; \
	  sleep $$gap; n=$$((n+1)); gap=$$((gap*2)); \
	done; \
	if [ -z "$$watch" ]; then \
	  watch=$$asked; \
	  echo "Building for DEVICE=$$watch as asked; the watch could not confirm it."; \
	elif [ -n "$$asked" ] && [ "$$watch" != "$$asked" ]; then \
	  echo "DEVICE=$$asked was asked for, but the watch is a $$watch."; \
	  echo "A .prg built for another product fails on the watch, not at install time,"; \
	  echo "so this is refused. Drop DEVICE to build for the watch."; \
	  exit 1; \
	else \
	  echo "Watch detected: $$watch"; \
	fi; \
	grep -q '<iq:product id="'"$$watch"'"/>' $(MANIFEST) || { echo "$(MANIFEST) does not list $$watch."; exit 1; }; \
	$(SUBMAKE) --no-print-directory build DEVICE=$$watch || exit 1; \
	n=1; gap=$(BACKOFF); \
	until tools/sideload.sh install $(OUTPUT); do \
	  test $$n -lt $(TRIES) || { echo "Install failed after $(TRIES) attempts."; exit 1; }; \
	  echo "Install attempt $$n of $(TRIES) failed; trying again in $${gap}s."; \
	  sleep $$gap; n=$$((n+1)); gap=$$((gap*2)); \
	done
ifeq ($(EDITION),dev)
	@tools/sideload.sh log "$(APP).TXT"
endif

# The store bundle: one signed .iq with a .prg for every product the manifest names. The old
# bundle is deleted before the build, so a failed one cannot leave it at the path an upload is
# taken from. monkeyc's exit status crosses the pipe as a sentinel awk exits with. The development
# build goes to the store only as its beta, under the beta's id (make beta), and a manifest that
# carries that id is refused here, by check-manifests, before the old bundle is deleted.
EXPORT_STATUS := __monkeyc_status__:

## Build the signed .iq store bundle for EDITION, lite or premium, or for Sauna Demo [EDITION DEMO DEV_KEY EXPORT_DIR]
export:
	@test "$(EDITION)" != dev || { echo "The development build has no store listing: make export EDITION=lite, EDITION=premium or DEMO=1."; \
	  echo "For its store beta, under the beta's own id:  make beta"; exit 1; }
	@test -n "$(APP_VERSION)" || { echo "No MAJOR.MINOR.PATCH application version found in $(MANIFEST)."; exit 1; }
	@python3 tools/check-manifests.py --beta-id "$(BETA_ID)" >/dev/null || { \
	  echo "The manifests fail make check-manifests (a manifest with the beta id among the reasons): run it for the details."; exit 1; }
	$(require_sdk)
	$(require_key)
	$(require_programs)
	$(stamp)
	@rm -f "$(EXPORT)"
	@echo "Exporting $(EXPORT) for every product in $(MANIFEST)..."
	@rm -rf "$(EXPORT_STAGE)" && mkdir -p "$(EXPORT_STAGE)"
	@{ $(MONKEYC) $(EXPORT_FLAGS) -o "$(EXPORT_STAGE)/$(APP).iq"; echo "$(EXPORT_STATUS)$$?"; } | awk -v s='$(EXPORT_STATUS)' '\
	  (i = index($$0, s)) > 0 { if (i > 1) print substr($$0, 1, i - 1); \
	    status = substr($$0, i + length(s)); fflush(); next } \
	  { print; fflush() } \
	  END { exit status + 0 }'
	@mv "$(EXPORT_STAGE)/$(APP).iq" "$(EXPORT)"
	@echo "Export complete: $(EXPORT)"

# The development build's store bundle under BETA_ID, for its store beta, Sauna Beta (#35): the one
# way the development build reaches the store, and only under the beta's id, as export still
# refuses it. tools/export-beta.sh copies what git would commit, puts the beta id into the copy's
# manifest-dev.xml and "Sauna Beta" into its AppName, exports there with export's options and the
# development build's jungles, reads the id back out of the bundle, and runs check-dev-leak on it
# (every string of the development build, the beta's name, the file name against the id) before
# naming it BETA_EXPORT. Every earlier beta bundle goes first, whatever its version, so that only
# this run's can be picked for the upload. It needs the developer key, so CI does not run it: upload only a bundle
# built here, typing its version as the bundle's name says, then log the upload in
# store/beta/uploads.txt (docs/development.md).
## Build the development build's store bundle under the beta id, Sauna Beta, export/SaunaBeta-<X.Y.Z.N>-beta.iq [DEV_KEY EXPORT_DIR]
beta:
	@rm -f "$(EXPORT_DIR)"/SaunaBeta-*-beta.iq
	@test "$(EDITION)" = dev || { echo "make beta exports the development build, whose switch shows both editions: drop $(if $(filter 1,$(DEMO)),DEMO=1,EDITION=$(EDITION))."; exit 1; }
	@test "$(REPLAY)" != 1 || { echo "The replay is for the simulator, never the store: drop REPLAY=1."; exit 1; }
	@test -n "$(APP_VERSION)" || { echo "No MAJOR.MINOR.PATCH application version found in $(MANIFEST)."; exit 1; }
	@test -n "$(BETA_TYPED)" || { echo "No next beta version: fix store/beta/uploads.txt, as tools/beta_version.py says above."; exit 1; }
	@python3 tools/check-manifests.py --beta-id "$(BETA_ID)" >/dev/null || { \
	  echo "The manifests fail make check-manifests: run it for the details."; exit 1; }
	$(require_sdk)
	$(require_key)
	$(require_programs)
	$(stamp)
	@SDK_BIN="$(SDK_BIN)" DEV_KEY="$(DEV_KEY)" MANIFEST="$(MANIFEST)" BETA_ID="$(BETA_ID)" \
	  APP_VERSION="$(APP_VERSION)" BETA_TYPED="$(BETA_TYPED)" JUNGLES="$(JUNGLES)" EXPORT_OPTS="$(EXPORT_OPTS)" \
	  STAMP="$(STAMP)" tools/export-beta.sh "$(BETA_EXPORT)"

# The font tools: ttf2bmp turns a TTF into bitmap fonts, garmin-font-scaler drives it once per
# resolution. Neither comes with the SDK; docs/fonts.md says where they come from.
TTF2BMP_VERSION := 0.3.0
FONT_SCALER_VERSION := 0.3.0
# Exits 1 when $(1)'s version, MAJOR.MINOR.PATCH, is below $(2)'s, or is not one.
version_at_least = awk -v have="$(1)" -v need="$(2)" 'BEGIN { \
  if (have !~ /^[0-9]+\.[0-9]+\.[0-9]+$$/) exit 1; split(have, h, "."); split(need, n, "."); \
  for (i = 1; i <= 3; i++) { if (h[i] + 0 != n[i] + 0) exit (h[i] + 0 < n[i] + 0) } }'
# $(1) the command, $(2) its lowest version.
define require_tool
@have=$$($(1) --version 2>/dev/null | head -n 1 | sed -nE 's/.*[ v]([0-9]+\.[0-9]+\.[0-9]+).*/\1/p'); \
  $(call version_at_least,$$have,$(2)) || { \
  echo "make $@ needs $(1) $(2) or newer on PATH; found $${have:-none} (docs/fonts.md)."; exit 1; }
endef

## Check that PATH has ttf2bmp, new enough for the fonts
check-ttf2bmp:
	$(call require_tool,ttf2bmp,$(TTF2BMP_VERSION))
	@echo "$$(ttf2bmp --version | head -n 1) at $$(command -v ttf2bmp)."

## Check that PATH has garmin-font-scaler, new enough for the fonts
check-garmin-font-scaler:
	$(call require_tool,garmin-font-scaler,$(FONT_SCALER_VERSION))
	@echo "$$(garmin-font-scaler --version) at $$(command -v garmin-font-scaler)."

# The typefaces: Barlow Semi Condensed and Inconsolata from Google Fonts at a pinned commit, each
# file held to its SHA-256; Sauuna from its GitHub release, the zip and each file taken from it held
# to theirs (design/design.md §5.7). Each entry is the SHA-256, where it comes from and its name in
# resources/fonts. make check-fonts holds the committed files to these pins.
GOOGLE_FONTS_COMMIT := 0b58fb370093f9a9f4ff785d94405710b79de67c
GOOGLE_FONTS_RAW := https://raw.githubusercontent.com/google/fonts/$(GOOGLE_FONTS_COMMIT)/ofl
FONT_FILES := \
  69deb4d3626bcdce00331458e62de49e0ae58236626841014939dd8c5119abb4:inconsolata/static/Inconsolata-Bold.ttf:Inconsolata-Bold.ttf \
  29bd0cfd0fb2a45f9b057c834a057724bae1f63b525a8ac83d3e7525706d9f80:inconsolata/OFL.txt:OFL-Inconsolata.txt \
  bd299f4bc5b44d30be8d42e9bad3a5df7d66af1cd55d0ed72a8b8916360a1424:barlowsemicondensed/BarlowSemiCondensed-SemiBold.ttf:BarlowSemiCondensed-SemiBold.ttf \
  186d750eb496a4c17a76385f82be6aea2ac1cf2de074a811d63786cf374ea73f:barlowsemicondensed/OFL.txt:OFL-BarlowSemiCondensed.txt
SAUUNA_VERSION := 0.1.0
SAUUNA_SHA256 := dfbff7602f5672b6e5f85fafa27bd6de4deeea12c4bc92f78203159f4afd9a6c
SAUUNA_ZIP := https://github.com/wkusnierczyk/sauuna/releases/download/v$(SAUUNA_VERSION)/Sauuna-$(SAUUNA_VERSION).zip
SAUUNA_FILES := \
  4d48ed2fb8c08430d0d0e5ae1b5143cb2899b77d46c38f13dfd08a68391aec71:Sauuna-$(SAUUNA_VERSION)/fonts/ttf/Sauuna-Regular.ttf:Sauuna-Regular.ttf \
  1af85cb3ad929645d4fb84ffc1b6372ef28b9374fbbe62eddce3672e7fcfea9c:Sauuna-$(SAUUNA_VERSION)/OFL.txt:OFL-Sauuna.txt

## Download the typefaces and their licences again, at the pinned commit and release
font-sources:
	@tmp=$$(mktemp -d) || exit 1; trap 'rm -rf "$$tmp"' EXIT; mkdir "$$tmp/out" "$$tmp/zip" || exit 1; \
	for entry in $(FONT_FILES); do \
	  sum=$${entry%%:*}; rest=$${entry#*:}; from=$${rest%%:*}; to=$${rest#*:}; \
	  curl -fsSL -o "$$tmp/out/$$to" "$(GOOGLE_FONTS_RAW)/$$from" || { echo "Download of $$from failed."; exit 1; }; \
	  got=$$(openssl dgst -sha256 "$$tmp/out/$$to" | sed 's/.* //'); \
	  test "$$got" = "$$sum" || { echo "$$from has SHA-256 $$got, not the pinned $$sum."; exit 1; }; \
	done; \
	curl -fsSL -o "$$tmp/sauuna.zip" "$(SAUUNA_ZIP)" || { echo "Download of $(SAUUNA_ZIP) failed."; exit 1; }; \
	got=$$(openssl dgst -sha256 "$$tmp/sauuna.zip" | sed 's/.* //'); \
	test "$$got" = "$(SAUUNA_SHA256)" || { echo "Sauuna $(SAUUNA_VERSION)'s zip has SHA-256 $$got, not the pinned $(SAUUNA_SHA256)."; exit 1; }; \
	for entry in $(SAUUNA_FILES); do \
	  sum=$${entry%%:*}; rest=$${entry#*:}; from=$${rest%%:*}; to=$${rest#*:}; \
	  unzip -q -o -d "$$tmp/zip" "$$tmp/sauuna.zip" "$$from" && mv "$$tmp/zip/$$from" "$$tmp/out/$$to" || exit 1; \
	  got=$$(openssl dgst -sha256 "$$tmp/out/$$to" | sed 's/.* //'); \
	  test "$$got" = "$$sum" || { echo "$$from has SHA-256 $$got, not the pinned $$sum."; exit 1; }; \
	done; \
	mv "$$tmp"/out/* resources/fonts/
	@echo "The typefaces are Google Fonts' at $(GOOGLE_FONTS_COMMIT) and Sauuna $(SAUUNA_VERSION)."

# garmin-font-scaler writes every resources-<family>/fonts/ from resources/fonts/, and fonts.md.
# It does not refresh resources/fonts/'s own bitmaps, so those are copied from the reference
# resolution's; docs/fonts.md's table is copied from fonts.md. Six pixels between glyphs in the
# atlas: a glyph whose ink starts left of its origin (Barlow's j) spills into the gap, and with
# ttf2bmp's two the watch draws that column after the glyph before it (playbook, fonts.md).
FONT_PADDING := 6
## Regenerate the bitmap fonts, fonts.md, fonts.sha256 and docs/fonts.md's size table (needs ttf2bmp and garmin-font-scaler)
fonts:
	$(call require_tool,ttf2bmp,$(TTF2BMP_VERSION))
	$(call require_tool,garmin-font-scaler,$(FONT_SCALER_VERSION))
	@rm -f resources-round-*/fonts/*.fnt resources-round-*/fonts/*.png resources/fonts/*.fnt resources/fonts/*.png
	@garmin-font-scaler --padding $(FONT_PADDING) --table fonts.md
	@ref=$$(python3 -c 'import json; r = json.load(open("resources/fonts/resolutions.json"))["reference"]; print("resources-%s-%dx%d" % (r["shape"], *r["resolution"]))') && \
	  for f in $$(sed -nE 's/.*filename="([^"]+)\.fnt".*/\1/p' resources/fonts/fonts.xml); do \
	    cp "$$ref/fonts/$$f.fnt" "$$ref/fonts/$$f.png" resources/fonts/ || exit 1; done
	@python3 tools/check-font-config.py --write

# Pure Python, no SDK and no font tools, so it runs on a bare clone (with Git LFS).
## Check that the fonts agree with their configuration, the manifest and docs/fonts.md
check-fonts:
	@echo "Checking the fonts..."
	@python3 tools/check-font-config.py

# The palette: resources/palette holds the design's colours and resources-mip/palette the ones a
# 64-colour MIP screen draws instead. Which products those are comes from the device definitions.
## Rewrite monkey.jungle's mapping of the 64-colour products to resources-mip
mip:
	@python3 tools/mip-jungle.py --write

## Check that both palettes have the colours the app takes, the MIP one only colours of the 64
check-palettes:
	@python3 tools/mip-jungle.py --palettes

## Check that mapping, the palettes, and that each size's logo is for its products' kind of screen (needs the device definitions)
check-mip: check-palettes
	@python3 tools/mip-jungle.py
	@python3 tools/logo.py kinds

# What Garmin rates each watch for, shown before it is first worn in a sauna (design/design.md §18).
## Rewrite monkey.jungle's mapping and docs/devices.md's table of rated temperatures
rated:
	@python3 tools/rated-jungle.py --write

## Check that every product has its rated temperature, and that both are current
check-rated:
	@echo "Checking the rated temperatures..."
	@python3 tools/rated-jungle.py

# The built-in programs (design/design.md §10.1): programs/*.json in the program model's schema,
# the source the companion will ship too, held to the validator's rules (§11) and turned into the
# compact form the watch loads (§9.2).
## Regenerate resources/programs from programs/*.json
programs:
	@python3 tools/make-programs.py

## Check that the Running screen setting is declared at large, and listed after Watch in both editions
check-settings:
	@echo "Checking the settings' declarations..."
	@python3 tools/check-settings.py

## Check that the programs pass the validator and that resources/programs is current
check-programs:
	@echo "Checking the built-in programs..."
	@python3 tools/make-programs.py --check

## Rewrite the replay's recording, replay/resources/recording.json
replay:
	@python3 tools/make-replay.py

# The watch is tested against the simulator's output, never its own (design/design.md §19).
## Regenerate source/tests/Golden.mc from design/simulations/watch.html (needs Node.js)
golden:
	@node tools/make-golden.mjs

## Check that source/tests/Golden.mc is what the simulator computes (needs Node.js)
check-golden:
	@node tools/make-golden.mjs --check

# The launcher icons: their size is a per-device property, so the icons and the per-product
# mapping in monkey.jungle are generated from the manifest and the device definitions by
# garmin-graphics-generator's icons command, with tools/launcher_icon.py drawing. Both the
# command and the renderer's own check run in GRAPHICS_PYTHON, so that one Pillow draws
# everything: the check compares pixels.
#
# Every build, every time. Premium's icons are Lite's with the family's gold star, drawn by the same
# file's render_premium into premium/resources-icon-<size>/ and mapped from premium.jungle, which only
# Premium reads. The development build's are the inverse (black waves on an orange disc), drawn by
# render_dev into dev/resources-icon-<size>/ and mapped from dev.jungle, which only the development
# build reads (and so Sauna Beta, which is that build). No fallback icon for either: every product is
# mapped. Sauna Demo's are the development build's drawing, by render_demo into
# demo/resources-icon-<size>/, mapped from demo.jungle alone. docs/graphics.md's table serves every
# build, as their products are the same (make check-manifests): Lite's call writes it, and all check it.
#
# The same waves are the watch app's heat icon (source/Icons.mc, HEAT_SIGN), which the renderer
# writes from its geometry and its check holds to it, so the in-app icon cannot drift from the
# launcher icons.
## garmin-graphics-generator's virtual environment
GRAPHICS_VENV ?= $(HOME)/.local/share/venvs/garmin-graphics-generator
## The Python icons and check-icons run in: GRAPHICS_VENV's, else python3
GRAPHICS_PYTHON ?= $(shell test -x "$(GRAPHICS_VENV)/bin/python" && printf '%s' "$(GRAPHICS_VENV)/bin/python" || echo python3)
GRAPHICS_TOOL_VERSION := 0.8.1
ICONS_TOOL = "$(GRAPHICS_PYTHON)" -c 'import sys; from garmin_graphics_generator.cli import main; \
  sys.argv[0] = "garmin-graphics-generator"; sys.exit(main())'
ICONS_README := --readme docs/graphics.md --readme-anchor 'Each supported product is mapped to the icon its device asks for'
PREMIUM_ICONS := --manifest manifest-premium.xml --jungle premium.jungle --icon-root premium --no-fallback-icon
DEV_ICONS := --manifest manifest-dev.xml --jungle dev.jungle --icon-root dev --no-fallback-icon
DEMO_ICONS := --manifest manifest-demo.xml --jungle demo.jungle --icon-root demo --no-fallback-icon

define require_graphics_tool
@"$(GRAPHICS_PYTHON)" -c 'import sys; from importlib.metadata import version; \
  number = lambda v: tuple(int(part) for part in v.split(".")[:3]); \
  raise SystemExit(number(version("garmin_graphics_generator")) < number(sys.argv[1]))' \
  '$(GRAPHICS_TOOL_VERSION)' 2>/dev/null || { \
  echo "make $@ needs garmin-graphics-generator $(GRAPHICS_TOOL_VERSION) or newer, installed for"; \
  echo "GRAPHICS_PYTHON ($(GRAPHICS_PYTHON)); see docs/graphics.md."; exit 1; }
endef

## Check that GRAPHICS_PYTHON has garmin-graphics-generator, new enough for the icons [GRAPHICS_PYTHON]
check-garmin-graphics-generator:
	$(require_graphics_tool)
	@echo "garmin-graphics-generator is installed for $(GRAPHICS_PYTHON)."

## Regenerate the launcher icons of the builds, Premium's and Sauna Demo's too, their mappings in monkey.jungle, premium.jungle, dev.jungle and demo.jungle, docs/graphics.md's table, the covers, the site's icons and the in-app heat icon [GRAPHICS_PYTHON]
icons:
	$(require_graphics_tool)
	@echo "Generating the launcher icons..."
	@$(ICONS_TOOL) icons -R tools/launcher_icon.py $(ICONS_README)
	@echo "Generating Premium's launcher icons..."
	@$(ICONS_TOOL) icons -R tools/launcher_icon.py:render_premium $(PREMIUM_ICONS)
	@echo "Generating the development build's launcher icons..."
	@$(ICONS_TOOL) icons -R tools/launcher_icon.py:render_dev $(DEV_ICONS)
	@echo "Generating Sauna Demo's launcher icons..."
	@$(ICONS_TOOL) icons -R tools/launcher_icon.py:render_demo $(DEMO_ICONS)
	@echo "Drawing the covers and the site's icons..."
	@"$(GRAPHICS_PYTHON)" tools/launcher_icon.py cover
	@echo "Writing the in-app heat icon..."
	@"$(GRAPHICS_PYTHON)" tools/launcher_icon.py sign

## Check the builds' launcher icons, Premium's and Sauna Demo's too, their mappings, and their pixels, the covers' and the site's icons' against the renderer, and the in-app heat icon against its geometry [GRAPHICS_PYTHON]
check-icons:
	$(require_graphics_tool)
	@echo "Checking the launcher icons..."
	@$(ICONS_TOOL) icons $(ICONS_README) --check
	@echo "Checking Premium's launcher icons..."
	@$(ICONS_TOOL) icons $(PREMIUM_ICONS) $(ICONS_README) --check
	@echo "Checking the development build's launcher icons..."
	@$(ICONS_TOOL) icons $(DEV_ICONS) $(ICONS_README) --check
	@echo "Checking Sauna Demo's launcher icons..."
	@$(ICONS_TOOL) icons $(DEMO_ICONS) $(ICONS_README) --check
	@echo "Checking the icons' pixels against the renderer..."
	@"$(GRAPHICS_PYTHON)" tools/launcher_icon.py check

# The logo the app shows when it starts (design/design.md §5.1): design/logo/sauuna-logo-on-dark.svg
# drawn at 0.62 of each target resolution's width into resources-round-<W>x<H>/drawables/, which the
# compiler picks by device family, as it picks the fonts; on a 64-colour MIP screen's sizes in the
# MIP palette's colours (tools/logo.py). The logo is the owner's, all rights reserved. One Pillow and
# rsvg-convert draw and check it, as for the icons: the check compares pixels.
## Redraw the logo's bitmap for every screen size, from design/logo/sauuna-logo-on-dark.svg, and the wordmark's middle in source/Splash.mc (needs the device definitions) [GRAPHICS_PYTHON]
logo:
	@echo "Drawing the logo..."
	@"$(GRAPHICS_PYTHON)" tools/logo.py write

## Check the logo's bitmaps against the SVG, the simulator's copy of the logo, the watch's wordmark middle against the simulator's, and, with the device definitions, each size's kind of screen [GRAPHICS_PYTHON]
check-logo:
	@echo "Checking the logo..."
	@"$(GRAPHICS_PYTHON)" tools/logo.py check

# The hero generator, ghg (wkusnierczyk/garmin-hero-generator), which draws the store heroes. Its
# version is pinned in tools/make-screens.py, with its Pillow's and numpy's, as all three decide the
# pixels; uv's uvx runs it, so nothing is installed beforehand. make screens checks it before capturing.
## Check that the pinned hero generator runs, for screens (needs uv; the first run downloads it) [GRAPHICS_PYTHON]
check-ghg:
	@"$(GRAPHICS_PYTHON)" tools/make-screens.py --check-ghg

# The app's own screens, posed by capture/ and captured in the tester image, so nothing opens on
# the desktop. The AMOLED capture also gives Lite's store gallery and hero, the hero's smaller copy
# for the README and the site's pictures, the MIP one the site's MIP screen, and a third, of Premium's
# capture build (capture-premium.jungle) on the AMOLED watch, Premium's store gallery and hero
# (docs/graphics.md). Rerun it whenever what a screen draws changes: no check can tell.
## Capture every screen on one AMOLED and one MIP watch into docs/images, with both store editions' galleries and heroes and the site's pictures (needs Docker and uv) [GRAPHICS_PYTHON]
screens:
	$(require_graphics_tool)
	@"$(GRAPHICS_PYTHON)" tools/make-screens.py epix2pro47mm docs/images/screens-amoled.png --gallery
	@"$(GRAPHICS_PYTHON)" tools/make-screens.py fenix7x docs/images/screens-mip.png --screen docs/images/SaunaCaptureMip.webp
	@"$(GRAPHICS_PYTHON)" tools/make-screens.py epix2pro47mm --edition premium --gallery

## Check that the three manifests carry their pinned ids, none the beta's, and agree on everything else
check-manifests:
	@echo "Checking the manifests..."
	@python3 tools/check-manifests.py --beta-id "$(BETA_ID)"

## Test check-manifests against made-up trees: each change it exists for must fail it
test-manifests:
	@echo "Testing the manifests' check..."
	@python3 tools/test-check-manifests.py

# Lite's release build must not depend on any Premium-only file.
## Check that Lite's release .prg is the same without the Premium files [DEVICE DEV_KEY]
check-lite:
	$(require_sdk)
	$(require_key)
	@SDK_BIN="$(SDK_BIN)" DEV_KEY="$(DEV_KEY)" tools/check-lite-invariant.sh $(DEVICE)

# Nothing under dev/ may reach a store build: the jungles, and the strings in the binaries. A bundle
# under BETA_ID is the development build's store beta (make beta), and must hold them all instead.
## Check the store builds made so far for anything of the development build, and a beta bundle for all of it
check-dev-leak:
	@echo "Checking the store builds for the development build..."
	@python3 tools/check-dev-leak.py --beta-id "$(BETA_ID)"

## Build all four and check the store builds, Sauna Demo's among them, for anything of the development build [DEVICE DEV_KEY]
check-store:
	@for e in lite premium dev; do $(SUBMAKE) --no-print-directory build EDITION=$$e DEMO= || exit 1; done
	@$(SUBMAKE) --no-print-directory build DEMO=1 EDITION=
	@python3 tools/check-dev-leak.py --require --beta-id "$(BETA_ID)"

# Made-up bundles, 7-zip archives as monkeyc writes them, so it needs libarchive's tar: macOS's tar,
# or bsdtar on Linux (libarchive-tools). No SDK.
## Test check-dev-leak's bundles against made-up ones: a beta told from a store bundle by its id, and the names
test-dev-leak:
	@echo "Testing the development build's leak check on made-up bundles..."
	@python3 tools/test-check-dev-leak.py

## Test the beta's next typed version against made-up upload logs, and the tracked log
test-beta-version:
	@echo "Testing the beta's typed version..."
	@python3 tools/test-beta-version.py

## Test the device log step of tools/sideload.sh against a made-up watch
test-sideload:
	@echo "Testing the device log step of sideload..."
	@python3 tools/test-sideload.py

# The product page (docs/index.html) runs the watch simulator itself, in two copies: a generated
# script, docs/js/sauna-watch.js, holds design/simulations/watch.html's script whole, its bench and its
# stylesheet (docs/development.md, The product page). The page also carries copies of the Sauuna logo's
# files and of Sauuna's licence. check-page holds all of them to their sources; it needs Python alone.
## Write the product page's copy of the watch simulator, docs/js/sauna-watch.js, after a change to design/simulations/watch.html
page:
	@python3 tools/page-watch.py

## Check the product page's copies against their sources: the simulator's script, the logo's files, Sauuna's licence
check-page:
	@echo "Checking the product page's copies..."
	@python3 tools/page-watch.py --check
	@cmp design/logo/sauuna-logo-on-dark.svg docs/images/sauuna-logo-on-dark.svg
	@cmp design/logo/sauuna-logo.svg docs/images/sauuna-logo.svg
	@cmp resources/fonts/OFL-Sauuna.txt docs/fonts/OFL-Sauuna.txt

# Pages serves a Git LFS file as its pointer, and whatever docs/_config.yml does not exclude.
## Check what Pages publishes from docs/: no file is a Git LFS pointer, and every local file the page refers to is among them
check-published:
	@echo "Checking what the site publishes..."
	@python3 tools/check-published.py

## Test the check of what the site publishes on made-up sites: a published pointer, and a file missing, excluded or not in git, must each fail
test-published:
	@echo "Testing the check of what the site publishes..."
	@python3 tools/test-check-published.py

## Test check-page's generator: a changed simulator, an edited or missing copy, and a substitution that no longer fits must each fail
test-page-watch:
	@echo "Testing the product page's copy of the simulator..."
	@python3 tools/test-page-watch.py

# The page's pictures that make screens does not write, drawn from pictures already in the tree:
# the capture through simulated fog, Premium's gallery and both heroes as WebP (*.png is in Git LFS,
# whose pointers Pages serves). uv runs tools/page-pictures.py with the Pillow and numpy it pins.
## Write the product page's fogged capture, and its WebP copies of Premium's gallery and the editions' heroes; rerun after screens (needs uv)
pictures:
	@uv run tools/page-pictures.py

## Check the product page's fogged capture and WebP copies against what pictures would write (needs uv)
check-pictures:
	@uv run tools/page-pictures.py --check

## Test check-pictures: a source one level lighter or darker, or changed in a small spot, must fail it (needs uv)
test-pictures:
	@uv run tools/page-pictures.py --test

# release.yml runs on tags alone, so no pull request exercises the check in front of it: its
# refusals are tested here, on made-up trees.
## Check that a release could be tagged: make check-release VERSION=x.y.z
check-release:
	@test -n "$(VERSION)" || { echo "Name the release:  make check-release VERSION=x.y.z"; exit 1; }
	@python3 tools/release-notes.py "v$(VERSION)"

## Test the refusals of the release check, tools/release-notes.py
test-release:
	@echo "Testing the release check..."
	@python3 tools/test-release-notes.py

# The checks that need no SDK and nothing but Python, so they run on a bare clone; test-dev-leak
# also needs libarchive's tar, which macOS has. check-golden needs Node.js, check-icons
# garmin-graphics-generator, check-logo Pillow and rsvg-convert, and check-pictures uv: CI runs those
# beside it.
## Run the consistency checks: the manifests and their check's test, the fonts, the settings, the programs, the rated temperatures, the palettes, the product page's copies and what its site publishes, the leak check and its test, the tests of the tools, and the help
check: check-manifests test-manifests check-fonts check-settings check-programs check-rated check-palettes check-page test-page-watch check-published test-published check-dev-leak test-dev-leak test-beta-version test-release test-sideload check-help

## Remove build output
clean:
	@rm -rf SaunaApp*.prg SaunaDemo*.prg SaunaApp*-settings.json SaunaDemo*-settings.json *-fit_contributions.json test_build* *.debug.xml \
	  gen/ internal-mir/ external-mir/ export/ bin/ lite/resources-stamp premium/resources-stamp dev/resources-stamp demo/resources-stamp
	@echo "Clean complete."

## List the targets and the variables
help:
	@python3 tools/make-help.py Makefile \
	  $(foreach v,$(shell python3 tools/make-help.py Makefile --variables),'$(v)=$(subst ','\'',$($(v)))')
	@test -x "$(SDK_BIN)/monkeyc" || echo "No Connect IQ SDK at SDK_BIN: the targets that run the SDK locally need one."

## Check that every target and variable has help
check-help:
	@echo "Checking the help..."
	@python3 tools/make-help.py Makefile --check
