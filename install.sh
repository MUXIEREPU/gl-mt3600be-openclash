#!/bin/sh
# MIT License; see LICENSE. Generated distribution: ../install.sh
# Deliberately POSIX sh / BusyBox compatible. No network/service activation.
set -eu
export LC_ALL=C
umask 077
VERSION=0.1.0
BASE=/root/gl-openclash-backups
LOCK=/tmp/gl-openclash-installer.lock
WORK=
JOURNAL=
LOCKED=0
ATTEMPTED=0
SUCCESS=0
CORE_URL='https://github.com/MetaCubeX/mihomo/releases/download/v1.19.34/mihomo-linux-arm64-v1.19.34.gz'
CORE_SHA='daaf78a6240a282cdfd75bcbf98fe321f6bd52765cc29e79f344191198f0b50f'
CORE_BINARY_SHA='022da41e03ce70641a2f50c485b4f69ade8f1c7aeeece2cf1ec45c614a029441'

say() { printf '%s\n' "$*"; }
die() { say "错误：$*" >&2; exit 1; }

manifest() {
    cat <<'PACKAGES'
bash|5.1.16-1|14093a171f6a651e6c4c6e530472a2eab21323b8794b763f134d9077bca16191|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/bash_5.1.16-1_aarch64_cortex-a53.ipk
libdb47|4.7.25.4.NC-6|7c179c1e4be91aef41d041d2db578f93b8364cdf13f1f926bb89b62f5b1d22ad|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/libdb47_4.7.25.4.NC-6_aarch64_cortex-a53.ipk
libruby3.0|3.0.4-1|2efea292e994d78687d3cf6ea7e97fd755a92fb4500f17a93e6bc66a6790d28a|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/libruby3.0_3.0.4-1_aarch64_cortex-a53.ipk
libyaml|0.2.5-1|f6bed525657f9dd0bc5c6105237fc1b84af8c4e09251a374897b321961ba493d|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/libyaml_0.2.5-1_aarch64_cortex-a53.ipk
ruby-bigdecimal|3.0.4-1|2e0541c95fe171c95c09c73a5491d8348b4b8dfd7c1e2b0be1dffe199e56cb13|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-bigdecimal_3.0.4-1_aarch64_cortex-a53.ipk
ruby-date|3.0.4-1|abf390c8a4a2877a7470c743529bb8f25d813e12576867bd1db15296ff7161dd|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-date_3.0.4-1_aarch64_cortex-a53.ipk
ruby-dbm|3.0.4-1|ff5574e4b7bf640c50013e43fe89320a2217cfb703b03baa3d13ec05cdf4e82b|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-dbm_3.0.4-1_aarch64_cortex-a53.ipk
ruby-digest|3.0.4-1|cb4d29247ab33751ca7d15fa41afd8f4f7bdbccbd4626168f4130d0376f94507|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-digest_3.0.4-1_aarch64_cortex-a53.ipk
ruby-enc|3.0.4-1|6a26884a68ee0771f9894f14cca00d8f815d0a56a14d2c9451b2cb3a51510913|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-enc_3.0.4-1_aarch64_cortex-a53.ipk
ruby-forwardable|3.0.4-1|fb12270f916f4b60f23c03180befb653d0d47b9c63f25c72cc0c98c3f1d7d5f6|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-forwardable_3.0.4-1_aarch64_cortex-a53.ipk
ruby-pstore|3.0.4-1|45f69ca39fa1e5b81b2570a918472d10e1c2ca357c47a85973341e7c85fd83c5|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-pstore_3.0.4-1_aarch64_cortex-a53.ipk
ruby-psych|3.0.4-1|c12709c5441ef8a590c2cce19695b5140ce7f03cebe3edbb1bcbe5ef219e0087|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-psych_3.0.4-1_aarch64_cortex-a53.ipk
ruby-stringio|3.0.4-1|91e5f428746f4ad7607fe1d3650a5fd203abab47b293dbadc5a88d927190a2f8|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-stringio_3.0.4-1_aarch64_cortex-a53.ipk
ruby-strscan|3.0.4-1|3a0555ff1e7fc56e1b07a7275cd8702987c80554ad85dd2901dc6e016e82c319|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-strscan_3.0.4-1_aarch64_cortex-a53.ipk
ruby-yaml|3.0.4-1|a353c0afbf2d749a1a9466036f3b1c7fc753e031c9158b1ae3b4b930f4396b6d|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby-yaml_3.0.4-1_aarch64_cortex-a53.ipk
ruby|3.0.4-1|b949bae4fbd10990d3c4cdf1e2a97bdb612f6033d98eebc1aa95f1b89d9b1ceb|https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages/ruby_3.0.4-1_aarch64_cortex-a53.ipk
luci-app-openclash|0.48.002|f3f0d0514553aea8d542c62dc52ac26d1f79dbda24204280f1cb8ea7fff71e9e|https://github.com/vernesong/OpenClash/releases/download/v0.48.002/luci-app-openclash_0.48.002_all.ipk
PACKAGES
}
package_paths() {
    cat <<'PATHS'
bash|/bin/bash
bash|/bin/rbash
bash|/etc/bash.bashrc
bash|/etc/profile.d/sys_bashrc.sh
bash|/lib/upgrade/keep.d/bash
libdb47|/usr/lib/libdb-4.7.so
libdb47|/usr/lib/libdb-4.so
libruby3.0|/usr/lib/libruby.so.3.0
libruby3.0|/usr/lib/libruby.so.3.0.4
libyaml|/usr/lib/libyaml-0.so.2
libyaml|/usr/lib/libyaml-0.so.2.0.9
libyaml|/usr/lib/libyaml.so
ruby-bigdecimal|/usr/lib/ruby/3.0/aarch64-linux-gnu/bigdecimal.so
ruby-bigdecimal|/usr/lib/ruby/3.0/bigdecimal/jacobian.rb
ruby-bigdecimal|/usr/lib/ruby/3.0/bigdecimal/ludcmp.rb
ruby-bigdecimal|/usr/lib/ruby/3.0/bigdecimal/math.rb
ruby-bigdecimal|/usr/lib/ruby/3.0/bigdecimal/newton.rb
ruby-bigdecimal|/usr/lib/ruby/3.0/bigdecimal/util.rb
ruby-bigdecimal|/usr/lib/ruby/3.0/bigdecimal.rb
ruby-bigdecimal|/usr/lib/ruby/gems/3.0/specifications/default/bigdecimal-3.0.0.gemspec
ruby-date|/usr/lib/ruby/3.0/aarch64-linux-gnu/date_core.so
ruby-date|/usr/lib/ruby/3.0/date.rb
ruby-date|/usr/lib/ruby/gems/3.0/specifications/default/date-3.1.3.gemspec
ruby-dbm|/usr/lib/ruby/3.0/aarch64-linux-gnu/dbm.so
ruby-dbm|/usr/lib/ruby/gems/3.0/specifications/default/dbm-1.1.0.gemspec
ruby-digest|/usr/lib/ruby/3.0/aarch64-linux-gnu/digest/bubblebabble.so
ruby-digest|/usr/lib/ruby/3.0/aarch64-linux-gnu/digest/md5.so
ruby-digest|/usr/lib/ruby/3.0/aarch64-linux-gnu/digest/rmd160.so
ruby-digest|/usr/lib/ruby/3.0/aarch64-linux-gnu/digest/sha1.so
ruby-digest|/usr/lib/ruby/3.0/aarch64-linux-gnu/digest/sha2.so
ruby-digest|/usr/lib/ruby/3.0/aarch64-linux-gnu/digest.so
ruby-digest|/usr/lib/ruby/3.0/digest/sha2.rb
ruby-digest|/usr/lib/ruby/3.0/digest.rb
ruby-digest|/usr/lib/ruby/gems/3.0/specifications/default/digest-3.0.0.gemspec
ruby-enc|/usr/lib/ruby/3.0/aarch64-linux-gnu/enc/encdb.so
ruby-enc|/usr/lib/ruby/3.0/aarch64-linux-gnu/enc/euc_jp.so
ruby-enc|/usr/lib/ruby/3.0/aarch64-linux-gnu/enc/iso_8859_1.so
ruby-enc|/usr/lib/ruby/3.0/aarch64-linux-gnu/enc/utf_16be.so
ruby-enc|/usr/lib/ruby/3.0/aarch64-linux-gnu/enc/utf_16le.so
ruby-enc|/usr/lib/ruby/3.0/aarch64-linux-gnu/enc/utf_32be.so
ruby-enc|/usr/lib/ruby/3.0/aarch64-linux-gnu/enc/utf_32le.so
ruby-forwardable|/usr/lib/ruby/3.0/forwardable/impl.rb
ruby-forwardable|/usr/lib/ruby/3.0/forwardable.rb
ruby-forwardable|/usr/lib/ruby/gems/3.0/specifications/default/forwardable-1.3.2.gemspec
ruby-pstore|/usr/lib/ruby/3.0/pstore.rb
ruby-pstore|/usr/lib/ruby/gems/3.0/specifications/default/pstore-0.1.1.gemspec
ruby-psych|/usr/lib/ruby/3.0/aarch64-linux-gnu/psych.so
ruby-psych|/usr/lib/ruby/3.0/psych/class_loader.rb
ruby-psych|/usr/lib/ruby/3.0/psych/coder.rb
ruby-psych|/usr/lib/ruby/3.0/psych/core_ext.rb
ruby-psych|/usr/lib/ruby/3.0/psych/exception.rb
ruby-psych|/usr/lib/ruby/3.0/psych/handler.rb
ruby-psych|/usr/lib/ruby/3.0/psych/handlers/document_stream.rb
ruby-psych|/usr/lib/ruby/3.0/psych/handlers/recorder.rb
ruby-psych|/usr/lib/ruby/3.0/psych/json/ruby_events.rb
ruby-psych|/usr/lib/ruby/3.0/psych/json/stream.rb
ruby-psych|/usr/lib/ruby/3.0/psych/json/tree_builder.rb
ruby-psych|/usr/lib/ruby/3.0/psych/json/yaml_events.rb
ruby-psych|/usr/lib/ruby/3.0/psych/nodes/alias.rb
ruby-psych|/usr/lib/ruby/3.0/psych/nodes/document.rb
ruby-psych|/usr/lib/ruby/3.0/psych/nodes/mapping.rb
ruby-psych|/usr/lib/ruby/3.0/psych/nodes/node.rb
ruby-psych|/usr/lib/ruby/3.0/psych/nodes/scalar.rb
ruby-psych|/usr/lib/ruby/3.0/psych/nodes/sequence.rb
ruby-psych|/usr/lib/ruby/3.0/psych/nodes/stream.rb
ruby-psych|/usr/lib/ruby/3.0/psych/nodes.rb
ruby-psych|/usr/lib/ruby/3.0/psych/omap.rb
ruby-psych|/usr/lib/ruby/3.0/psych/parser.rb
ruby-psych|/usr/lib/ruby/3.0/psych/scalar_scanner.rb
ruby-psych|/usr/lib/ruby/3.0/psych/set.rb
ruby-psych|/usr/lib/ruby/3.0/psych/stream.rb
ruby-psych|/usr/lib/ruby/3.0/psych/streaming.rb
ruby-psych|/usr/lib/ruby/3.0/psych/syntax_error.rb
ruby-psych|/usr/lib/ruby/3.0/psych/tree_builder.rb
ruby-psych|/usr/lib/ruby/3.0/psych/versions.rb
ruby-psych|/usr/lib/ruby/3.0/psych/visitors/depth_first.rb
ruby-psych|/usr/lib/ruby/3.0/psych/visitors/emitter.rb
ruby-psych|/usr/lib/ruby/3.0/psych/visitors/json_tree.rb
ruby-psych|/usr/lib/ruby/3.0/psych/visitors/to_ruby.rb
ruby-psych|/usr/lib/ruby/3.0/psych/visitors/visitor.rb
ruby-psych|/usr/lib/ruby/3.0/psych/visitors/yaml_tree.rb
ruby-psych|/usr/lib/ruby/3.0/psych/visitors.rb
ruby-psych|/usr/lib/ruby/3.0/psych/y.rb
ruby-psych|/usr/lib/ruby/3.0/psych.rb
ruby-psych|/usr/lib/ruby/gems/3.0/specifications/default/psych-3.3.2.gemspec
ruby-stringio|/usr/lib/ruby/3.0/aarch64-linux-gnu/stringio.so
ruby-stringio|/usr/lib/ruby/gems/3.0/specifications/default/stringio-3.0.1.gemspec
ruby-strscan|/usr/lib/ruby/3.0/aarch64-linux-gnu/strscan.so
ruby-strscan|/usr/lib/ruby/gems/3.0/specifications/default/strscan-3.0.1.gemspec
ruby-yaml|/usr/lib/ruby/3.0/yaml/dbm.rb
ruby-yaml|/usr/lib/ruby/3.0/yaml/store.rb
ruby-yaml|/usr/lib/ruby/3.0/yaml.rb
ruby-yaml|/usr/lib/ruby/gems/3.0/specifications/default/yaml-0.1.1.gemspec
ruby|/usr/bin/ruby
ruby|/usr/lib/ruby/ruby3.0-bin
luci-app-openclash|/etc/config/openclash
luci-app-openclash|/etc/init.d/openclash
luci-app-openclash|/etc/uci-defaults/luci-openclash
luci-app-openclash|/etc/openclash/custom/openclash_custom_domain_dns.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_overwrite.sh
luci-app-openclash|/etc/openclash/custom/openclash_custom_fake_filter.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_chnroute6_pass.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_proxy_server_dns_policy.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_hosts.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_firewall_rules.sh
luci-app-openclash|/etc/openclash/custom/openclash_custom_domain_dns_policy.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_localnetwork_ipv6.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_rules_2.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_chnroute_pass.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_localnetwork_ipv4.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_fallback_filter.yaml
luci-app-openclash|/etc/openclash/custom/openclash_custom_rules.list
luci-app-openclash|/etc/openclash/custom/openclash_custom_sniffer.yaml
luci-app-openclash|/etc/openclash/rule_provider/oc-cn-domain.mrs
luci-app-openclash|/etc/openclash/Country.mmdb
luci-app-openclash|/etc/openclash/overwrite/Google_Play
luci-app-openclash|/etc/openclash/overwrite/Tailscale
luci-app-openclash|/etc/openclash/overwrite/WiFi_Calling
luci-app-openclash|/etc/openclash/overwrite/default
luci-app-openclash|/etc/openclash/china_ip_route.ipset
luci-app-openclash|/etc/openclash/china_ip6_route.ipset
luci-app-openclash|/etc/openclash/GeoSite.dat
luci-app-openclash|/usr/share/rpcd/acl.d/luci-app-openclash.json
luci-app-openclash|/usr/share/ucitrack/luci-app-openclash.json
luci-app-openclash|/usr/share/openclash/ruby.sh
luci-app-openclash|/usr/share/openclash/YAML.rb
luci-app-openclash|/usr/share/openclash/uci.rb
luci-app-openclash|/usr/share/openclash/openclash_core.sh
luci-app-openclash|/usr/share/openclash/openclash_sub_parser.lua
luci-app-openclash|/usr/share/openclash/openclash_geo.sh
luci-app-openclash|/usr/share/openclash/openclash.sh
luci-app-openclash|/usr/share/openclash/openclash_ps.sh
luci-app-openclash|/usr/share/openclash/openclash_watchdog.sh
luci-app-openclash|/usr/share/openclash/openclash_debug_dns.lua
luci-app-openclash|/usr/share/openclash/openclash_download_dashboard.sh
luci-app-openclash|/usr/share/openclash/openclash_lgbm.sh
luci-app-openclash|/usr/share/openclash/openclash_custom_domain_dns.sh
luci-app-openclash|/usr/share/openclash/openclash_curl.sh
luci-app-openclash|/usr/share/openclash/yml_groups_get.sh
luci-app-openclash|/usr/share/openclash/yml_change.sh
luci-app-openclash|/usr/share/openclash/uci.sh
luci-app-openclash|/usr/share/openclash/openclash_oix_checkin.lua
luci-app-openclash|/usr/share/openclash/ui/zashboard/workbox-9c191d2f.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/favicon.svg
luci-app-openclash|/usr/share/openclash/ui/zashboard/pwa-192x192.png
luci-app-openclash|/usr/share/openclash/ui/zashboard/favicon-dark.svg
luci-app-openclash|/usr/share/openclash/ui/zashboard/pwa-512x512.png
luci-app-openclash|/usr/share/openclash/ui/zashboard/manifest.webmanifest
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/earth-surface-DQPefyI6.webp
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/earth-day-O5DYyPrv.webp
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/index-Bis4tMDI.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/EarthGlobeCard-CbjEh1D_.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/palette-DPyxzM37.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/background-DTLDDGUj.jpg
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/earth-night-DiMNTAKM.webp
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/TwemojiMozilla-flags-B12sb_Bp.woff2
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/dae-BJ1zpMDJ.jpg
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/metacubex-BlQkOUXT.jpg
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/NotoColorEmoji-flagsonly-CWWDk9km.ttf
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/EarthGlobeCard-DQPfbIzt.css
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/earth-renderer-Dh_x8rMR.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/index-fq7b3-2W.css
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/connection-geoip-database-B2t4Raxf.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/assets/geoip.worker-CYCCgy29.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/index.html
luci-app-openclash|/usr/share/openclash/ui/zashboard/favicon.ico
luci-app-openclash|/usr/share/openclash/ui/zashboard/pwa-maskable-192x192.png
luci-app-openclash|/usr/share/openclash/ui/zashboard/registerSW.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/sw.js
luci-app-openclash|/usr/share/openclash/ui/zashboard/icon.svg
luci-app-openclash|/usr/share/openclash/ui/zashboard/apple-touch-icon.png
luci-app-openclash|/usr/share/openclash/ui/zashboard/THIRD_PARTY_NOTICES.md
luci-app-openclash|/usr/share/openclash/ui/zashboard/pwa-maskable-512x512.png
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Bd3BWBbf.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/zCo8YTa5.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DHkWfWu6.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/B2CAxdfu.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/B_Uqu7KV.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/qJWlEoPG.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DuZXMLJE.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CUvzJNAt.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Bi_avzX3.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/x6FEGU3C.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BFQOL4Dk.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CsoAJYCJ.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Cb77PmyL.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/yaml.worker-DGKmOKaI.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/bTUPykUw.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CN_Nghz4.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Ccqxoc3l.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BcyQas2p.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/ClokyNUc.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DZnzKxHn.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/codicon.DCmgc-ay.ttf
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BeLoErbe.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/logs.Q2SQK0Af.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DoK9qmu2.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/error-500.BzL8eALg.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DRW-0Lhn.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/entry.CBixxIW8.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/VLvKerys.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/B81JHF0y.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/editor.worker-hV6wJDRp.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/TMkXfW8G.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DEAcrcR5.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/proxies.BLVKTTG3.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/config.oXQmXwUK.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BgFH2HuY.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/wENznhKU.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/connections.Cd5OCWAM.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/monaco-setup.COQM9i0P.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DQzhxSoY.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CraUWTpL.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DQmlqnM8.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/4qo_TJow.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CJVTGQb5.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/default.5A1GF4GB.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/C1OqGxPv.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/traffic.BZwB8MEO.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CfeO-LkQ.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/D4Mckzq6.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/B6QmXETh.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/B2RwuQ_Y.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/C1hicTaW.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/rules.B5NWNgq3.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/control.D0LwdCdp.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/R_csuFHy.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/editor.d-_yvVgq.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Button.D9vsIAbY.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DFKJeFsr.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/9VDUcqlT.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/B7KlE-hj.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/error-404.B2f2yOK1.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/B7XokPgu.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Ctgsf8FI.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CqySFKrx.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/overview.CTR8EHmD.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Pzt4ggdk.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Bblt4sWU.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CR7PbbFE.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BnzenBa1.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/C-1o3f6S.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CFNiPofZ.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Rrl1Mf6E.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/VtE2iZDn.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Cs7ANLT1.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/D4igTEfk.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BKfc0fFV.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/D_AIrrR1.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Bo2WL74_.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BOuC2ZS2.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DyFRmneU.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Ycp8ahFk.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/D8a5xtGw.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/D32eau90.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Crr3u_DA.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/C9JB5ckZ.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BBWL5ylc.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/6NHKHhdR.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BQDPwKZT.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DEvTTd4d.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Due_hCGt.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/D5ekGe-U.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DcZ6ca2v.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Modal.DKesUzzi.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/C9XSDi89.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/-gffx_nJ.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DFKg64Ya.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/D9Hoqlnw.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/2sPhP1uy.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CH4rSyzB.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/OnboardingEmptyState.Ct6zLkIm.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DY6xjcCU.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/o_2HIVhZ.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Ciqi3uZL.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/DPhPUZnp.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CxS9iUrV.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/Dhm-f3w4.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CYxgMHVy.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/BO3rEkig.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/TwemojiMozilla-flags.B12sb_Bp.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CQ1kTK2S.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/CO4wOTTu.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/C62kyCLo.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_nuxt/useAppearance.hvmSNszs.css
luci-app-openclash|/usr/share/openclash/ui/metacubexd/CNAME
luci-app-openclash|/usr/share/openclash/ui/metacubexd/favicon.svg
luci-app-openclash|/usr/share/openclash/ui/metacubexd/pwa-192x192.png
luci-app-openclash|/usr/share/openclash/ui/metacubexd/200.html
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/mUm0eTfamh3-N48vpdGRyU1-8P_4QNM1H-GR9VkmaVo-E21d7LMNlUytZ2o2uaz6GXP771FCmWYkyio2ejxryFg.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/KMzk6ptaouoRl0pusYNLIoZ27ufg20n7FjJ0r-jWX24-evmKS3cTd7KDwv5oVFiF4mwiN1qzHIYcMr18MtkX_YU.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/LOyDiycmdc284_x2PD8CKYz5cDiR1bvb6TdlwA0zW0s-ap4WMcTz1MBJHpMZlE5MzrbWeElXKfB4EeQJuwR793A.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/4LCKN0m2mWPjCD0Vg9ZxJ8hmIpE4ZUvT6wD610sQ3xQ-Tvw7sjBhFGZ6EWRXywmjm7BQjP55tT_R9T6v5YfzwGo.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/ofWS0IfeK_KhqRnikx2Co7qe5YKZmoqGqoP4DSYij1U-_ofRanqowt6OGJBwb7qtGvU6ktG24_LiXZazouoWpDY.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/5Uc1gNFjdWhvWuSCZAsc_KC7PRQ8dSy-6_2-9J2yfkk-j1Y4C4rMRleKY2joVhkot9UpPmfABEsrsuDfKG3QJIE.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/OfcLxPoYN4z-8y8M9zu0Lgp54b5Y92RcBeUfxpfwMDY-0y0pF9QqHnKQaabEVfxS1MzVRmO0Jc_zlIZi74obv3Y.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/icpQ3IFJA0mIrVln0qyi-EvCdm5pv5oS__KZwBVcj2o-3UqbZ1wQb8y3GLqtWlf20RgFLj861gtVRD9IWIxUygk.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/cG9bT2Rs2wiXiudTcBbVHAP8NMYWSL32yGVzrjFKb4M-8cAYaNW_GKa8bPWNt62mbVYKHutBAOOXFILll_PsRU0.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/g7BqkA7uFNDI7eI1pzx_5kzyxVueaAPKInjDHKnyCVE-rhGg5KPGrwlT4UBKeLa0Nc37lA7xFq5WcK5PZmLJfWQ.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/dSpBk9EdNZcjl8BVvxvaTZugpF82DPW56k94wdlcmEc-O8K0fmcIPYdTe6plKwcD69_SoxqvChiImre8p6VPPKk.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/9ZFRJH8Df7SbrP8j5KgC-ZLn9gb1pCWo8G9nFtxgcMQ-EyGwRsKbziIn3DnympkstqXjIDKYICanPtmtVOnxkSA.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/0BHDupFl2CWCe8Ht57JjRElqtRm4w3OaWdbdbcYNe7M-_Zv4nKkXFw7udPt2Y9VUPPAAPn5xlSz7-MFfN2mU3Lw.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/8jC3-1nM22MOOOUOpFvcJfCmHgDwWxJS8N7UggifZYY-asoANahgLf4q1qOPyngavpeqon9_izlETTXfe5Ithr8.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/HHVyYFetjSnAMoAsHyG7VlXWlW9HR9skWh_RgpLlAk4-yHQGjuyu1IMhLHv6ZZLXBV2M_ez3NlJHg7ho0MHGhhc.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/2uj_NkgfcQ3iYnC8ta4ZjyGs0SQG5G8mTV9oTj2xhdk-OwpznulC9p3zW2ObRx0B51k6g1pPy2dUscCCpm_AchI.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/CkxZ8SnY8ZppZqgQG8swA5c-q9nVbv-9vyoUoPla7JI-RdFZKpBPbhkz_K7cepi8LXb_TOmZ5GL0GmK_cjXd1qo.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/AsEJQEfkU0qunVYWAPueu8RGAg5hTo3kNzUt6XTw0zM-IOANSBgts8tg6KjK82QaqLoQyM_hFwYy9TaiQ_I2uRc.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/8ttekgdTgvCkovyeTQZqskfy0dYRy5afQbIR-nG3XpQ-jRXYNQM2VwQOkADB_pwchHeF2Q0ISvsVs_wFd6FiS6k.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/jyn5EWxbXux8roFTYzZO9pZ0sYE58a7qdf4QyvFsFHc-vDZ7Zk0QlPIOPQcacDE30IaDsklbi0tTxrsa_V_OVjg.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/asDbZN4mAiciWG8XORT25XqmGyK-zogmTYnblp3pVF4-FGfuoN0TSZzxs0_GHKLx4D-M9Hqhp_fbCODfd4SlMpo.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/vFJFVYMeF4SNq9_9jbsFgjkWqsj7xU4tgEc8hk6bKvA-uG8FVyK2fumEENugz2bwVrLqwY7YVP0g_t2oyGuwO9Q.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/nArJRSx2Q24CGpdJJWGwkxKDhHq0xGvqfIamLxzjDjo-Mltmvj57qb9_unPzZYqCLr-qzIs90nwFqUYE1Tl0eYw.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/AsIupFAeXnc8EeKJ3Bzhy5tKUlFo3vxm7xHaubFA08A-YrRsOOt3iKCLcm2Pu5fqAAkM_bVZsGPdTiJpxDjXDoc.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/FgiUOrCnyqHgSsiMw3bPlXJv0qHxBYl0440tdW9jAwM-R9dtGSBkuEEiILTacQhp8WyE02txSq3B7JfOfXDW_uY.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/Uq9LPEX26JTSK0gaNQn_6Z3pVOPFb1aIFVxuUFAjYBE-TDIVAiZtfw7lleo9WReLlozuDd68_MbAu2ZRGoMRkdc.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/DzszzorZ5O_YqWq6oS8V82335SNybMUhSCcSYa40KQM-jnTR4jvLVmdaih6m51J9wjp8ghB9NSpItDVLjTnoTO8.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/94jBSMN2q8k-mwt9PC-tVG5Xs5k1rEBNDrP9eoW_4DA-j1W30ucBnsJtpkDfRSNomos9AEfcvtgDfyyX4SKhBDE.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/2jtKtjn0jVUoC-Z7Cf8SbbyAq7lWLO_YmjHrE0jt6os-s_gu8XvkQiqM_341oryL2NWuuio3LSudT9bWkGkZuLQ.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/yZXiTO8lc29KbhbsIOqgeKiLjnNedg-HOtkV0o7UtWU-nPJL30mZaI72Qy1WDkWplqib3zQz3yFnnLwvRgeFKDU.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/7w4X4tGJFS7OWo1GoNl6cvsXligoB8Z-xWbQFrYWGQE-8h5xTfzAA_h9VIWTxNB67Ucry5cQRTjJhoZaHShhl5M.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/_fonts/xFR3Nl6fsInXTackRCpfgVTJKL8DQxw-1oEkWSe9Y5I-e_L9Ue7eE-1gHzR0pCgXjLetn5FMSaElSfnTCnuDUnw.woff2
luci-app-openclash|/usr/share/openclash/ui/metacubexd/pwa-512x512.png
luci-app-openclash|/usr/share/openclash/ui/metacubexd/manifest.webmanifest
luci-app-openclash|/usr/share/openclash/ui/metacubexd/config.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/maskable-icon-512x512.png
luci-app-openclash|/usr/share/openclash/ui/metacubexd/apple-touch-icon-180x180.png
luci-app-openclash|/usr/share/openclash/ui/metacubexd/index.html
luci-app-openclash|/usr/share/openclash/ui/metacubexd/favicon.ico
luci-app-openclash|/usr/share/openclash/ui/metacubexd/sw.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/404.html
luci-app-openclash|/usr/share/openclash/ui/metacubexd/workbox-2fbc6a65.js
luci-app-openclash|/usr/share/openclash/ui/metacubexd/pwa-64x64.png
luci-app-openclash|/usr/share/openclash/yml_stats_get.sh
luci-app-openclash|/usr/share/openclash/openclash_version.lua
luci-app-openclash|/usr/share/openclash/openclash_chnroute.sh
luci-app-openclash|/usr/share/openclash/log.sh
luci-app-openclash|/usr/share/openclash/yml_groups_set.sh
luci-app-openclash|/usr/share/openclash/yml_proxys_set.sh
luci-app-openclash|/usr/share/openclash/yml_proxys_get.sh
luci-app-openclash|/usr/share/openclash/openclash_debug_getcon.lua
luci-app-openclash|/usr/share/openclash/openclash_etag.sh
luci-app-openclash|/usr/share/openclash/openclash_update.sh
luci-app-openclash|/usr/share/openclash/openclash_urlencode.lua
luci-app-openclash|/usr/share/openclash/openclash_nginx.sh
luci-app-openclash|/usr/share/openclash/res/sub_ini.list
luci-app-openclash|/usr/share/openclash/res/default.yaml
luci-app-openclash|/usr/share/openclash/res/cdn.list
luci-app-openclash|/usr/share/openclash/openclash_debug.sh
luci-app-openclash|/usr/share/openclash/yml_rules_change.sh
luci-app-openclash|/usr/share/openclash/openclash_streaming_unlock.lua
luci-app-openclash|/usr/share/openclash/openclash_history_get.sh
luci-app-openclash|/usr/share/openclash/openclash_get_network.lua
luci-app-openclash|/usr/lib/lua/luci/i18n/openclash.zh-cn.lmo
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/config-subscribe.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/client.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/proxy-providers-config.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/rule-providers-file-manage.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/proxy-groups-config.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/proxy-providers-file-manage.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/proxies-config.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/config-overwrite.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/servers.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/custom-dns-edit.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/config-subscribe-edit.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/other-file-edit.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/log.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/config.lua
luci-app-openclash|/usr/lib/lua/luci/model/cbi/openclash/settings.lua
luci-app-openclash|/usr/lib/lua/luci/view/openclash/update_config.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/myip.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/flush_dns_cache.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/switch_dashboard.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/oix_login.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/developer.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/debug.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/guide.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/input_file_name.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/config_merge_editor.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/server_url.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/config_editor.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/other_stream_option.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/cfg_check.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/config_upload.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/sub_info_show.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/upload.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/update.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/switch_mode.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/log.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/oixcloud.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/config_edit.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/status.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/subconverter_version.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/flush_smart_cache.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/input_rename.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/tblsection.htm
luci-app-openclash|/usr/lib/lua/luci/view/openclash/generate_age.htm
luci-app-openclash|/usr/lib/lua/luci/controller/openclash.lua
luci-app-openclash|/usr/lib/lua/luci/openclash.lua
luci-app-openclash|/www/luci-static/resources/openclash/js/config_edit.js
luci-app-openclash|/www/luci-static/resources/openclash/js/log.js
luci-app-openclash|/www/luci-static/resources/openclash/js/chart.umd.min.js
luci-app-openclash|/www/luci-static/resources/openclash/js/subconverter-version.js
luci-app-openclash|/www/luci-static/resources/openclash/js/cm6.min.js
luci-app-openclash|/www/luci-static/resources/openclash/js/oix_login.js
luci-app-openclash|/www/luci-static/resources/openclash/js/lint-worker.min.js
luci-app-openclash|/www/luci-static/resources/openclash/js/myip.js
luci-app-openclash|/www/luci-static/resources/openclash/js/merge_editor.js
luci-app-openclash|/www/luci-static/resources/openclash/js/editors.js
luci-app-openclash|/www/luci-static/resources/openclash/js/md-render.min.js
luci-app-openclash|/www/luci-static/resources/openclash/js/common.js
luci-app-openclash|/www/luci-static/resources/openclash/js/other_stream_option.js
luci-app-openclash|/www/luci-static/resources/openclash/js/server_url.js
luci-app-openclash|/www/luci-static/resources/openclash/js/oc-icons.js
luci-app-openclash|/www/luci-static/resources/openclash/js/guide.js
luci-app-openclash|/www/luci-static/resources/openclash/js/status.js
luci-app-openclash|/www/luci-static/resources/openclash/js/update.js
luci-app-openclash|/www/luci-static/resources/openclash/js/config_upload.js
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-settings.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-upload.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-config-edit.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-cm6.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-log.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-client.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-config.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-update.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-common.css
luci-app-openclash|/www/luci-static/resources/openclash/css/oc-guide.css
luci-app-openclash|/www/luci-static/resources/openclash/img/logo.png
luci-app-openclash|/www/luci-static/resources/openclash/img/oixcloud.png
luci-app-openclash|/www/luci-static/resources/openclash/fonts/TwemojiMozilla-flags.woff2
PATHS
}
expected_feeds() {
    cat <<'FEEDS'
src/gz glinet_core https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/kmod-5.4.281/aarch64_cortex-a53/kmod
src/gz glinet_gli_pub https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/glinet
src/gz glinet_gli_packages https://fw.gl-inet.com/releases/v21.02-SNAPSHOT/mt7987a/packages/aarch64_cortex-a53/packages
FEEDS
}
installed_version() {
    opkg list-installed "$1" | awk -v p="$1" '$1 == p {print $3}'
}
check_device() {
    [ "$(id -u)" = 0 ] || die '请在路由器 SSH 中以 root 身份执行。'
    for cmd in opkg ubus jsonfilter uci curl sha256sum tar gzip cmp awk sed grep find sort timeout ip iptables-save ip6tables-save readlink; do
        command -v "$cmd" >/dev/null 2>&1 || die "缺少原厂基础命令 $cmd；停止，不自动替换系统组件。"
    done
    [ "$(ubus call system board | jsonfilter -e '@.board_name')" = glinet,gl-mt3600be ] || die '仅支持 GL-MT3600BE。'
    [ "$(uname -r)" = 5.4.281 ] || die 'Linux 内核版本不匹配。'
    [ "$(uname -m)" = aarch64 ] || die '需要 ARM64。'
    [ "$(cat /etc/glversion)" = 4.9.2 ] || die '仅验证过原厂 4.9.2 固件。'
    grep -qx "DISTRIB_TARGET='mediatek/mt7987'" /etc/openwrt_release || die 'target 不匹配。'
    grep -qx "DISTRIB_ARCH='aarch64_cortex-a53'" /etc/openwrt_release || die '软件包架构不匹配。'
    expected_feeds > "$WORK/feeds.expected"
    # Accept the observed .cn regional endpoint as well; compare paths exactly.
    # Package downloads remain pinned to manifest URLs, never rewritten in router settings.
    sed '/^[[:space:]]*#/d; /^[[:space:]]*$/d; s@https://fw\.gl-inet\.cn/@https://fw.gl-inet.com/@g' /etc/opkg/distfeeds.conf > "$WORK/feeds.actual"
    cmp -s "$WORK/feeds.expected" "$WORK/feeds.actual" || die '原厂软件源与验证组合不同。'
    for f in /etc/opkg/*.conf; do
        [ "$f" = /etc/opkg/distfeeds.conf ] && continue
        if grep -Eq '^[[:space:]]*src(/gz)?[[:space:]]' "$f"; then die "发现额外软件源 $f"; fi
    done
    say '设备、固件、CPU 和原厂软件源匹配。'
}
check_fresh() {
    [ -z "$(installed_version luci-app-openclash)" ] || die '已安装 OpenClash；本工具不覆盖、不升级。'
    for p in /etc/openclash /etc/config/openclash /etc/init.d/openclash /usr/share/openclash /www/luci-static/resources/openclash /etc/uci-defaults/luci-openclash /etc/nginx/conf.d/openclash.conf /etc/nginx/conf.d/openclash.locations; do
        [ ! -e "$p" ] && [ ! -L "$p" ] || die "发现已有文件 $p；停止以保护现有环境。"
    done
    [ -z "$(find /etc/rc.d -name '*openclash')" ] || die '已有 OpenClash 启动项。'
    ! pidof clash clash_meta mihomo >/dev/null 2>&1 || die '已有代理内核运行。'
    [ -z "$(uci changes)" ] || die '存在尚未提交的 UCI 设置，请先处理。'
    [ "$(df -Pk /overlay | awk 'END {print $4}')" -ge 204800 ] || die 'overlay 可用空间不足 200 MiB。'
    [ "$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)" -ge 45000 ] || die '可用内存不足 45000 KiB。'
}
check_hash() {
    [ "$(sha256sum "$1" | awk '{print $1}')" = "$2" ] || die "校验失败：$(basename "$1")"
}
download() {
    # No HTTP downgrade, mirror, proxy subscription, or insecure certificate option.
    curl --fail --location --proto '=https' --proto-redir '=https' --connect-timeout 20 --max-time 240 --retry 2 -o "$2.part" "$1" || die '下载失败，未跳过校验；可稍后重新运行。'
    check_hash "$2.part" "$3"
    mv "$2.part" "$2"
}
network_snapshot() {
    iptables-save | sed '/^#/d; s/\[[0-9]*:[0-9]*\]/[]/g' > "$1.ipv4"
    ip6tables-save | sed '/^#/d; s/\[[0-9]*:[0-9]*\]/[]/g' > "$1.ipv6"
    { ip -4 rule show; ip -4 route show table all; ip -6 rule show; ip -6 route show table all; } | sed 's/expires [0-9]*sec/expires DYNAMIC/g' > "$1.routes"
}
network_unchanged() {
    network_snapshot "$JOURNAL/after"
    for item in ipv4 ipv6 routes; do
        cmp -s "$JOURNAL/before.$item" "$JOURNAL/after.$item" || return 1
    done
}
originals_unchanged() {
    sha256sum -c "$JOURNAL/original-files.sha256" > "$JOURNAL/file-check.log" 2>&1 || return 1
    opkg list-installed > "$JOURNAL/packages.after"
    while IFS= read -r line; do
        grep -Fqx "$line" "$JOURNAL/packages.after" || return 1
    done < "$JOURNAL/packages.before"
}
backup() {
    say '备份配置与软件包数据库到路由器持久存储……'
    tar -czf "$JOURNAL/settings.tar.gz" /etc /usr/lib/opkg /lib/functions.sh /lib/upgrade/keep.d > "$JOURNAL/backup.log" 2>&1 || die '备份失败。'
    gzip -t "$JOURNAL/settings.tar.gz" || die '备份压缩校验失败。'
    tar -tzf "$JOURNAL/settings.tar.gz" > "$JOURNAL/backup-files.txt"
    for p in etc/config/network etc/config/wireless etc/config/dhcp etc/config/firewall usr/lib/opkg/status; do
        grep -qx "$p" "$JOURNAL/backup-files.txt" || die "备份缺少 $p"
    done
    sha256sum "$JOURNAL/settings.tar.gz" > "$JOURNAL/backup.sha256"
    opkg list-installed > "$JOURNAL/packages.before"
    # Bash legitimately registers /bin/bash in /etc/shells. Preserve that file in the backup.
    find /etc /www /usr/lib/lua/luci /usr/share/gl-ngx -type f ! -path /etc/shells -exec sha256sum '{}' ';' > "$JOURNAL/original-files.sha256"
    network_snapshot "$JOURNAL/before"
    say "备份：$JOURNAL/settings.tar.gz（含私密设置，请下载到电脑保管，勿上传 GitHub）"
}
prepare_packages() {
    manifest > "$WORK/manifest"
    package_paths > "$WORK/paths"
    : > "$WORK/needed"
    while IFS='|' read -r name version digest url; do
        have=$(installed_version "$name")
        if [ -n "$have" ]; then
            [ "$have" = "$version" ] || die "依赖 $name 已安装版本 $have，与固定版本 $version 不同。"
            continue
        fi
        say "下载并验证 $name $version"
        download "$url" "$WORK/$name.ipk" "$digest"
        printf '%s\n' "$name" >> "$WORK/needed"
        awk -F '|' -v p="$name" '$1==p {print $2}' "$WORK/paths" > "$WORK/one-paths"
        while IFS= read -r path; do
            [ ! -e "$path" ] && [ ! -L "$path" ] || die "软件包文件将覆盖已有路径：$path"
        done < "$WORK/one-paths"
    done < "$WORK/manifest"
    sort "$WORK/needed" > "$WORK/needed.sorted"
    set --
    while IFS= read -r name; do set -- "$@" "$WORK/$name.ipk"; done < "$WORK/needed"
    opkg --noaction install "$@" > "$JOURNAL/plan.log" 2>&1 || die "软件包模拟安装失败，见 $JOURNAL/plan.log"
    validate_plan "$JOURNAL/plan.log" "$WORK/needed.sorted" || die '安装计划出现升级、替换或未经允许的依赖。'
}
validate_plan() {
    ! grep -Eiq 'Upgrading|Downgrading|Removing|Collected errors|Cannot satisfy|conflict|reinstall' "$1" || return 1
    awk '/^Installing / {print $2}' "$1" | sort > "$WORK/planned"
    cmp -s "$WORK/planned" "$2"
}
quarantine() {
    if [ -f /etc/uci-defaults/luci-openclash ]; then
        mkdir -p /usr/share/openclash/gl-safe-disabled
        mv /etc/uci-defaults/luci-openclash /usr/share/openclash/gl-safe-disabled/luci-openclash.original
    fi
}
inactive() {
    ! pidof clash clash_meta mihomo >/dev/null 2>&1 || return 1
    [ "$(uci -q get openclash.config.enable || true)" != 1 ] || return 1
    [ -z "$(find /etc/rc.d -name '*openclash')" ] || return 1
}
clear_luci_cache() {
    # Rebuild only the disposable menu index, without restarting LuCI/nginx/rpcd.
    rm -f /tmp/luci-indexcache /tmp/luci-indexcache.*
}
rollback_inactive() {
    inactive || { say '已启用或运行过代理的环境不能用此离线回退；保留备份，停止自动处理。'; return 1; }
    quarantine || return 1
    # Only this install transaction may own these paths (fresh-install guard + local journal).
    for hook in preinst postinst prerm postrm prerm-pkg postinst-pkg; do
        file=/usr/lib/opkg/info/luci-app-openclash.$hook
        if [ -f "$file" ]; then
            cp "$file" "$JOURNAL/hook-$hook" || return 1
            printf '#!/bin/sh\nexit 0\n' > "$file" || return 1
        fi
    done
    if [ -n "$(installed_version luci-app-openclash)" ]; then
        opkg flag ok luci-app-openclash || return 1
        IPKG_NO_SCRIPT=1 opkg remove luci-app-openclash > "$JOURNAL/rollback.log" 2>&1 || return 1
    fi
    package_paths | awk -F '|' '$1=="luci-app-openclash" {print $2}' > "$WORK/remove-paths"
    while IFS= read -r path; do rm -f "$path" || return 1; done < "$WORK/remove-paths"
    rm -f /etc/openclash/core/clash_meta /etc/openclash/core/.gl-safe-core.part /usr/share/openclash/gl-safe-disabled/luci-openclash.original || return 1
    # Remove only empty package directories; never recursively delete user configuration.
    for dir in /etc/openclash /usr/share/openclash /www/luci-static/resources/openclash; do
        [ ! -d "$dir" ] || find "$dir" -depth -type d -exec rmdir '{}' ';' 2>/dev/null || true
    done
    printf 'rolled-back\n' > "$JOURNAL/state" || return 1
    clear_luci_cache || return 1
    say '已撤回本次 OpenClash 与内核文件。共享依赖及备份保留；未调用服务停止/重启脚本。'
}
cleanup() {
    result=$?
    trap - EXIT INT TERM HUP
    if [ "$result" != 0 ] && [ "$ATTEMPTED" = 1 ] && [ "$SUCCESS" = 0 ]; then
        say '安装未完成，尝试仅撤回本次未启用的 OpenClash……'
        if ! rollback_inactive; then say "自动回退未完成，请保留日志：$JOURNAL"; fi
    fi
    if [ -n "$WORK" ]; then
        case "$WORK" in /tmp/gl-openclash-check.*|/root/gl-openclash-backups/run-*/stage)
            rm -rf "$WORK" ;;
        esac
    fi
    if [ "$LOCKED" = 1 ]; then rmdir "$LOCK" 2>/dev/null || true; fi
    [ -z "$JOURNAL" ] || say "本次记录：$JOURNAL"
    exit "$result"
}
install_all() {
    check_fresh
    [ ! -L "$BASE" ] || die '备份目录不能是符号链接。'
    mkdir -p "$BASE"; chmod 700 "$BASE"
    JOURNAL=$(mktemp -d "$BASE/run-$(date +%Y%m%d-%H%M%S)-XXXXXX")
    printf '%s\n' "$VERSION" > "$JOURNAL/installer-version"
    printf 'preparing\n' > "$JOURNAL/state"
    rmdir "$WORK" 2>/dev/null || rm -rf "$WORK"
    WORK=$JOURNAL/stage; mkdir "$WORK"
    backup
    prepare_packages
    # Download everything before installing anything; decompress directly on flash, not tmpfs.
    download "$CORE_URL" "$WORK/mihomo.gz" "$CORE_SHA"
    gzip -t "$WORK/mihomo.gz" || die '内核压缩数据损坏。'
    set --
    while IFS= read -r name; do
        [ "$name" = luci-app-openclash ] || set -- "$@" "$WORK/$name.ipk"
    done < "$WORK/needed"
    if [ "$#" -gt 0 ]; then
        say '安装固定版本的原厂依赖（不升级已有软件包）……'
        opkg install "$@" > "$JOURNAL/dependencies.log" 2>&1 || die '依赖安装失败；已安装的共享依赖保留，见日志。'
    fi
    originals_unchanged || die '依赖安装后检测到意外变化；停止。'
    network_unchanged || die '网络状态在安装期间发生变化；停止，不覆盖当前网络。'
    sha256sum /etc/shells >> "$JOURNAL/original-files.sha256"
    ruby -e 'require "yaml"; abort unless YAML.load("answer: 42")["answer"] == 42'
    say '安装 OpenClash，跳过自动初始化并保持停用……'
    ATTEMPTED=1
    printf 'installing\n' > "$JOURNAL/state"
    rc=0
    IPKG_NO_SCRIPT=1 opkg install "$WORK/luci-app-openclash.ipk" > "$JOURNAL/openclash.log" 2>&1 || rc=$?
    quarantine
    [ "$rc" = 0 ] || die 'OpenClash 安装失败。'
    mkdir -p /etc/openclash/core /etc/openclash/config /etc/openclash/proxy_provider /etc/openclash/rule_provider /etc/openclash/history
    secret=$(ruby -e 'print File.binread("/dev/urandom", 24).unpack1("H*")')
    auth=$(ruby -e 'print File.binread("/dev/urandom", 24).unpack1("H*")')
    [ "${#secret}" = 48 ] && [ "${#auth}" = 48 ] || die '随机口令生成失败。'
    uci batch <<UCI
set openclash.config.enable='0'
set openclash.config.auto_update='0'
set openclash.config.auto_restart='0'
set openclash.config.core_version='linux-arm64'
set openclash.config.dashboard_password='$secret'
set openclash.gl_safe_auth=authentication
set openclash.gl_safe_auth.enabled='1'
set openclash.gl_safe_auth.username='Clash'
set openclash.gl_safe_auth.password='$auth'
commit openclash
UCI
    unset secret auth
    chmod 600 /etc/config/openclash
    opkg flag hold luci-app-openclash > "$JOURNAL/hold.log"
    gzip -dc "$WORK/mihomo.gz" > /etc/openclash/core/.gl-safe-core.part
    check_hash /etc/openclash/core/.gl-safe-core.part "$CORE_BINARY_SHA"
    chmod 755 /etc/openclash/core/.gl-safe-core.part
    mv /etc/openclash/core/.gl-safe-core.part /etc/openclash/core/clash_meta
    env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin GOMEMLIMIT=24MiB timeout 20 /etc/openclash/core/clash_meta -v > "$JOURNAL/core-version.txt"
    grep -q 'Mihomo Meta v1.19.34 linux arm64' "$JOURNAL/core-version.txt" || die '内核版本不匹配。'
    # stdin bypasses config.Init; -t parses and exits without listeners or firewall application.
    env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin GOMEMLIMIT=24MiB timeout 30 /etc/openclash/core/clash_meta -t -d "$WORK" -f - > "$JOURNAL/core-check.txt" 2>&1 <<'YAML'
port: 0
socks-port: 0
mixed-port: 0
redir-port: 0
tproxy-port: 0
mode: rule
allow-lan: false
external-controller: ""
dns:
  enable: false
  nameserver: []
  default-nameserver: [127.0.0.1]
  fallback: []
  fallback-filter:
    geoip: false
tun:
  enable: false
  auto-route: false
  auto-redirect: false
iptables:
  enable: false
ntp:
  enable: false
geo-auto-update: false
profile:
  store-selected: false
  store-fake-ip: false
rules:
  - MATCH,DIRECT
YAML
    grep -q 'test is successful' "$JOURNAL/core-check.txt" || die '离线校验失败。'
    inactive || die '检测到意外启用状态。'
    [ "$(uci -q get openclash.config.enable)" = 0 ] || die '停用状态异常。'
    [ ! -e /etc/uci-defaults/luci-openclash ] || die '初始化脚本未隔离。'
    clear_luci_cache
    originals_unchanged || die '原有文件或软件包发生意外变化。'
    network_unchanged || die '网络状态发生变化；停止，不自动重置网络。'
    package_paths | awk -F '|' '$1=="luci-app-openclash" {print $2}' > "$WORK/owned"
    printf '%s\n' /etc/openclash/core/clash_meta /usr/share/openclash/gl-safe-disabled/luci-openclash.original >> "$WORK/owned"
    : > "$JOURNAL/managed.sha256"
    while IFS= read -r path; do
        [ ! -f "$path" ] || sha256sum "$path" >> "$JOURNAL/managed.sha256"
    done < "$WORK/owned"
    printf 'installed-disabled\n' > "$JOURNAL/state"
    printf '%s\n' "$JOURNAL" > "$BASE/latest"
    SUCCESS=1
    say '安装完成。代理关闭、无开机自启，未改原厂 DNS/防火墙/路由。请重新登录 LuCI。'
    say '浏览器打开 http://路由器LAN地址:8080/cgi-bin/luci/ ，服务 → OpenClash。'
    say '安装包已设为 hold；后续升级、正式启用及已运行后的卸载需另行检查兼容性。'
}
rollback_command() {
    [ ! -L "$BASE" ] && [ -f "$BASE/latest" ] || die '没有本工具成功安装的记录。'
    JOURNAL=$(cat "$BASE/latest")
    case "$JOURNAL" in "$BASE"/run-*) ;; *) die '安装记录路径无效。';; esac
    [ "$(readlink -f "$JOURNAL")" = "$JOURNAL" ] || die '安装记录路径异常。'
    [ "$(cat "$JOURNAL/state")" = installed-disabled ] || die '记录不处于可回退状态。'
    [ "$(installed_version luci-app-openclash)" = 0.48.002 ] || die '当前 OpenClash 版本已变化。'
    inactive || die '插件已启用或已有启动项，不能使用离线回退。'
    sha256sum -c "$JOURNAL/managed.sha256" > "$WORK/rollback-check.log" 2>&1 || die '插件文件已修改，拒绝自动删除。'
    # Imported user configurations/providers are never removed by an offline rollback.
    [ -z "$(find /etc/openclash/config /etc/openclash/proxy_provider /etc/openclash/history -type f)" ] || die '发现用户配置或运行记录；拒绝自动回退。'
    originals_unchanged || die '原有系统文件/包已变化；请人工核对。'
    network_unchanged || die '网络状态与安装前不同；拒绝自动回退。'
    rollback_inactive || die '回退未完成，请查看本地日志。'
    network_unchanged || die '网络状态与安装前不同；未自动重置网络。'
}
main() {
    case "${1:-help}" in
        help|--help|-h)
            say "GL-MT3600BE 原厂 OpenClash 安装器 $VERSION"
            say '用法：sh install.sh check | install | status | rollback'
            say 'install 会备份并安装，但不会启用代理或开机自启。'
            return ;;
        check|install|status|rollback) ;;
        *) die '未知命令，请使用 --help。';;
    esac
    mkdir "$LOCK" 2>/dev/null || die '另一个安装器正在运行，或上次异常退出留下锁；请先检查。'
    LOCKED=1
    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM HUP
    WORK=$(mktemp -d /tmp/gl-openclash-check.XXXXXX)
    check_device
    case "$1" in
        check) say '检查完成，仅检查了设备组合；实际安装还会检查残留、空间、依赖和文件冲突。';;
        status)
            say "OpenClash：$(installed_version luci-app-openclash)"
            say "enable=$(uci -q get openclash.config.enable || true)"
            find /etc/rc.d -name '*openclash'
            say "内核进程：$(pidof clash clash_meta mihomo || true)" ;;
        install) install_all ;;
        rollback) rollback_command ;;
    esac
}
if [ "${1:-}" != --library ]; then main "$@"; fi
