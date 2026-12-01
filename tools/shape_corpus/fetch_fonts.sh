#!/bin/sh
# Downloads the 40 fonts tools/shape_corpus's downloaded-font run shapes
# (the README's "Checked against HarfBuzz"): one face per family from
# Google Fonts' repository at a fixed commit, all SIL OFL 1.1, each checked
# against its SHA-256. They cover scripts and font engineering the installed
# fonts don't: Arabic (SIL's Scheherazade New, Lateef and Harmattan among
# them), nine Indic scripts, Sinhala, Myanmar, Khmer, Thai, Tibetan, Korean,
# Hebrew, Ethiopic and SIL's Latin. About 18 MB, into fonts/ beside this
# script (its .gitignore keeps them out of commits). Then, from oglyph's root:
#
#   odin run tools/shape_corpus -o:speed -- -random:600 -quiet tools/shape_corpus/fonts/*.ttf
set -eu
cd "$(dirname "$0")/fonts"
COMMIT=3be84ecb1cb6f259e6766badc72d86fcb28f5232
sum() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -c1-64; }
fetch() { # file path-in-ofl (URL-encoded) sha256 script
	if [ -f "$1" ] && [ "$(sum "$1")" = "$3" ]; then return; fi
	curl -fsSL --retry 3 -o "$1" "https://raw.githubusercontent.com/google/fonts/$COMMIT/ofl/$2"
	if [ "$(sum "$1")" != "$3" ]; then echo "fetch_fonts.sh: $1 isn't the file pinned here" >&2; rm -f "$1"; exit 1; fi
}
fetch 'Amiri-Regular.ttf' amiri/Amiri-Regular.ttf ab391c4147d054c48976e98322ad0eefe1427aa0e0502a12a4c75d80a70cfcd7 # Arabic
fetch 'ScheherazadeNew-Regular.ttf' scheherazadenew/ScheherazadeNew-Regular.ttf 794bac8dc9e83d1d620bc471ea694f5f31d0965ce8006490a79dfc51a2d283b3 # Arabic
fetch 'Lateef-Regular.ttf' lateef/Lateef-Regular.ttf fcbd9e0227a4d7238880defa5fd74c012d69351150709e559a8577446145c2fc # Arabic
fetch 'Harmattan-Regular.ttf' harmattan/Harmattan-Regular.ttf 5fbaafc51ad21663729b168afaff5f28d3e3087f1fc736ada32d7cd99674c0e0 # Arabic
fetch 'ReemKufi[wght].ttf' reemkufi/ReemKufi%5Bwght%5D.ttf 33ead1986cd48c138c4d906c9e5a6341877268461f97623409a2014de1cd4aa4 # Arabic
fetch 'Cairo[slnt,wght].ttf' cairo/Cairo%5Bslnt%2Cwght%5D.ttf 667c987182391c91f4e57a2f455b1794fb5e3ee6ca4ef3383e86bb690fa9c964 # Arabic
fetch 'ArefRuqaa-Regular.ttf' arefruqaa/ArefRuqaa-Regular.ttf ceb786d83ba92f35e96efcd8623c2858d288e0c543c8761ba35b1020989464f9 # Arabic
fetch 'Vazirmatn[wght].ttf' vazirmatn/Vazirmatn%5Bwght%5D.ttf 696249a2c74b39ffdef55de4df2809c5b639d3ff80d618d8160a095d2fd49dca # Arabic
fetch 'Hind-Regular.ttf' hind/Hind-Regular.ttf 01de158022f53077b52303e46de3b0ab5fb245222a7ffe25a2a57fdd9e969162 # Devanagari
fetch 'Kalam-Regular.ttf' kalam/Kalam-Regular.ttf 57cecb63d4608019371954274ae1d8c397764debd5b19d4a33c1efa4dc923c0b # Devanagari
fetch 'Martel-Regular.ttf' martel/Martel-Regular.ttf b733e56144115d5da6a6415d2971ab97b7262948d172e27309ad00ce9096b876 # Devanagari
fetch 'Tillana-Regular.ttf' tillana/Tillana-Regular.ttf fd907100fa0c131db999960bb7ac71243e515c330ee16e18f28fa8958bd1811b # Devanagari
fetch 'HindSiliguri-Regular.ttf' hindsiliguri/HindSiliguri-Regular.ttf 45071a7da902a74877f432722f525d00502d61aef71fca4cab3da8a23156c33d # Bengali
fetch 'BalooDa2[wght].ttf' balooda2/BalooDa2%5Bwght%5D.ttf 8b62a8c4dbe659be5e4d40c19b7b3012120335b333205c5aa101b45cdb449cff # Bengali
fetch 'TiroBangla-Regular.ttf' tirobangla/TiroBangla-Regular.ttf a763523dc3f90a71962cb8d9400b8f0a86b40b2cb01676f165101a2967127ae4 # Bengali
fetch 'Catamaran[wght].ttf' catamaran/Catamaran%5Bwght%5D.ttf f6ee331c381f441454225196d7930d4d0a31554d7f1f9c8c58149ca9e122b294 # Tamil
fetch 'MuktaMalar-Regular.ttf' muktamalar/MuktaMalar-Regular.ttf 51904041260855ef4ba2bf845c9bc6511ea330157b704a44c85b029195d32a73 # Tamil
fetch 'Ramabhadra-Regular.ttf' ramabhadra/Ramabhadra-Regular.ttf 68c57789cdf358d70fa7f1fba7f9b93a09541018278dc2fdd98ab82d14a8ffad # Telugu
fetch 'HindGuntur-Regular.ttf' hindguntur/HindGuntur-Regular.ttf 2f9b4d31507c92fe1d54e5256904e41d91698b952c90d66bfe926cd156dac4eb # Telugu
fetch 'BalooTamma2[wght].ttf' balootamma2/BalooTamma2%5Bwght%5D.ttf 364e7b33fafe3f94eb121b4db36423e1b0fbef278af0b1a8d3643c65567b9d3c # Kannada
fetch 'TiroKannada-Regular.ttf' tirokannada/TiroKannada-Regular.ttf 5543779e9eaecf5fcafc2275b37cddd70eddb7352af35da028ab8228b4593050 # Kannada
fetch 'Manjari-Regular.ttf' manjari/Manjari-Regular.ttf 16460924696bfea2a2f71b4201d8786867c6413b548ecbd22bc6bfe55be90f95 # Malayalam
fetch 'Chilanka-Regular.ttf' chilanka/Chilanka-Regular.ttf c6ce47d1a8d387310469c8e355351ff2bd4106030c2a45f1cef0c93215075ed7 # Malayalam
fetch 'HindVadodara-Regular.ttf' hindvadodara/HindVadodara-Regular.ttf 064d35104e20e5508f2ed40d0634e30fb5f990aa011d884e0b4541c0fb9d881d # Gujarati
fetch 'BalooPaaji2[wght].ttf' baloopaaji2/BalooPaaji2%5Bwght%5D.ttf 44f70c760b100c3073e2e1287d4e1e745a96f4e4082e67236882ffa8c773652e # Gurmukhi
fetch 'BalooBhaina2[wght].ttf' baloobhaina2/BalooBhaina2%5Bwght%5D.ttf d22904b7337723201c910edf70be2de6136ec65be366f2b0e6489860f1343f04 # Oriya
fetch 'AbhayaLibre-Regular.ttf' abhayalibre/AbhayaLibre-Regular.ttf d4279d38a0012fa54d340979694e70e3235266220dedc0d7000131345fb33bd4 # Sinhala
fetch 'Padauk-Regular.ttf' padauk/Padauk-Regular.ttf c89cf56e572abda9652d9e54203bd729b0c59541c4b569046b9b61acd0b532f3 # Myanmar
fetch 'PadyakkeExpandedOne-Regular.ttf' padyakkeexpandedone/PadyakkeExpandedOne-Regular.ttf fcdc6cb3fc277895c98fc120acaf12d421c911bba768eba2891049b5df225032 # Myanmar
fetch 'Battambang-Regular.ttf' battambang/Battambang-Regular.ttf 1fd3eb9960911396cb7955f2c68afe5ee21c2c14f8097e945d05b768ed4de942 # Khmer
fetch 'Hanuman[wght].ttf' hanuman/Hanuman%5Bwght%5D.ttf 0cb2c9dd733d7357d5b673f55d756ff9ef50dd68af9dc217c0d5a71719665536 # Khmer
fetch 'KantumruyPro[wght].ttf' kantumruypro/KantumruyPro%5Bwght%5D.ttf 613bc1b1ca4e26f5f8ac98d223b76f5ed0cb79e7c3fa6558c2bd6929efe043ae # Khmer
fetch 'Sarabun-Regular.ttf' sarabun/Sarabun-Regular.ttf 226d4f368fbc0457990ddef2692679badfd2c1a4e89e5ac4d43c10ba7743b2f1 # Thai
fetch 'Jomolhari-Regular.ttf' jomolhari/Jomolhari-Regular.ttf 4507597ac6d8faad3908c06a4698167f8204a1101d38bf32b04582cc2d22e86c # Tibetan
fetch 'NanumGothic-Regular.ttf' nanumgothic/NanumGothic-Regular.ttf 76f45ef4a6bcff344c837c95a7dcc26e017e38b5846d5ae0cdcb5b86be2e2d31 # Korean
fetch 'DoHyeon-Regular.ttf' dohyeon/DoHyeon-Regular.ttf 35644be7f28e0a68a447b1f7af351dcde5674b870f24f7b5f43e26d00b4ab653 # Korean
fetch 'FrankRuhlLibre[wght].ttf' frankruhllibre/FrankRuhlLibre%5Bwght%5D.ttf f9bf26966681037aae894b031bd0dcf2c1bfdfa128dd0640cf276fe62a338a43 # Hebrew
fetch 'AbyssinicaSIL-Regular.ttf' abyssinicasil/AbyssinicaSIL-Regular.ttf f0e4fb92ee26967a3e6462342494956a3798b952345f917e1388913bb191cf2b # Ethiopic
fetch 'CharisSIL-Regular.ttf' charissil/CharisSIL-Regular.ttf 346337374aa347d64ee015b26d441f1970d8631914e2f3941b00e1c4761e28c5 # Latin
fetch 'Andika-Regular.ttf' andika/Andika-Regular.ttf 202b96b1f174a4a43baefe885b40dacacb81786755efd08ed4b7704e79c45515 # Latin
echo "fonts in $(pwd): 40, SIL OFL 1.1 (google/fonts at $COMMIT)"
