/// 独立验收（2026-11-30 第三批植物）：地涌金莲 / 仙人掌 / 海葵草「火焰花同款」全套接入。
///
/// ## 立场
/// 期望值**独立写死**（15 物种、普通 7 / 精英 8、240h / 480h、7 张静态图、
/// 3 段 × 27 帧、3 段 4.1s 专属音效），不从实现常量反推；只钉「文件存在 /
/// WebP 画布尺寸 / 命名 / 音轨时长 / 候选链顺序 / pubspec 登记」，**不写死像素值**。
///
/// ## 额外护栏（本批关键验收）
/// 海葵草（`species_anemone_grass`）种子期命中 `shared/hydro_seed*` 水培图，
/// 地涌金莲 / 仙人掌命中 `shared/shared_seed*` 土培图 —— 白名单只有两个 id，
/// 且水培特例只在 `seed` 阶段生效（宪法 C20：无物种专属种子图）。
library qa_new_species_batch3_test;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:sunflower_time/core/i18n/species_l10n.dart';
import 'package:sunflower_time/core/i18n/species_lore_l10n.dart';
import 'package:sunflower_time/data/local/plant_seed.dart';
import 'package:sunflower_time/domain/entities/enums.dart';
import 'package:sunflower_time/domain/entities/plant_species.dart';
import 'package:sunflower_time/l10n/generated/app_localizations_en.dart';
import 'package:sunflower_time/l10n/generated/app_localizations_zh.dart';
import 'package:sunflower_time/presentation/child/widgets/plant_artwork.dart';

/// 期望值独立写死（顺序 = 物种表末尾顺序）。
const List<_Spec> _kSpecies = <_Spec>[
  _Spec(
    id: 'species_golden_lotus',
    dir: 'golden_lotus',
    zhName: '地涌金莲',
    enName: 'Golden Lotus',
    premium: true,
    growthHours: 480,
  ),
  _Spec(
    id: 'species_cactus',
    dir: 'cactus',
    zhName: '仙人掌',
    enName: 'Cactus',
    premium: false,
    growthHours: 240,
  ),
  _Spec(
    id: 'species_anemone_grass',
    dir: 'anemone_grass',
    zhName: '海葵草',
    enName: 'Anemone Grass',
    premium: true,
    growthHours: 480,
  ),
];

const int _kExpectedSpeciesCount = 15;
const int _kExpectedCommonCount = 7;
const int _kExpectedPremiumCount = 8;
const int _kFramesPerTransition = 27;
const double _kAudioSeconds = 4.1;

const List<String> _kStaticSuffixes = <String>[
  'sprout',
  'sprout_wilting',
  'sprout_dead',
  'adult',
  'adult_bloomed',
  'adult_wilting',
  'adult_dead',
];

const List<String> _kTransitions = <String>[
  'seed_to_sprout',
  'sprout_to_adult',
  'adult_to_bloomed',
];

final RegExp _han = RegExp(r'[\u4e00-\u9fff]');

String _root() {
  final String cwd = Directory.current.path;
  if (File('$cwd/pubspec.yaml').existsSync()) return cwd;
  Directory dir = Directory.current;
  for (int i = 0; i < 5; i++) {
    dir = dir.parent;
    if (File('${dir.path}/pubspec.yaml').existsSync()) return dir.path;
  }
  return cwd;
}

String _abs(String rel) => '${_root()}/$rel';

void _expectFile(String rel, {int? webpArea}) {
  final File f = File(_abs(rel));
  expect(f.existsSync(), isTrue, reason: '缺素材：$rel');
  expect(f.lengthSync(), greaterThan(0), reason: '空文件：$rel');
  if (webpArea != null) {
    expect(_webpArea(f), webpArea, reason: '$rel 画布面积漂移');
  }
}

void main() {
  final AppLocalizationsZh zh = AppLocalizationsZh();
  final AppLocalizationsEn en = AppLocalizationsEn();

  group('A · 物种表 / 双语名 / 图鉴 / 定价档位', () {
    test('物种表 15 种，末尾恰为 地涌金莲 → 仙人掌 → 海葵草（普通 7 / 精英 8）', () {
      expect(kSeedPlantSpecies.length, _kExpectedSpeciesCount);
      expect(
        kSeedPlantSpecies.sublist(12).map((PlantSpecies s) => s.id).toList(),
        <String>[
          'species_golden_lotus',
          'species_cactus',
          'species_anemone_grass',
        ],
      );
      // 火焰花仍是第 12 种（上一批接入，未被本批挤掉）。
      expect(kSeedPlantSpecies[11].id, 'species_flame_flower');
      expect(
        kSeedPlantSpecies.where((PlantSpecies s) => !s.isPremium).length,
        _kExpectedCommonCount,
      );
      expect(
        kSeedPlantSpecies.where((PlantSpecies s) => s.isPremium).length,
        _kExpectedPremiumCount,
      );
      for (final _Spec s in _kSpecies) {
        expect(
          kSeedPlantSpecies.where((PlantSpecies p) => p.id == s.id),
          hasLength(1),
          reason: '${s.id} 必须恰好出现一次',
        );
      }
    });

    for (final _Spec s in _kSpecies) {
      test('${s.zhName}：落库基线名 / 稀有度 / 成长时长 / 免费基线', () {
        final PlantSpecies sp =
            kSeedPlantSpecies.firstWhere((PlantSpecies p) => p.id == s.id);
        expect(sp.name, s.zhName, reason: 'name 是中文落库基线，不翻译');
        expect(sp.rarity, s.premium ? Rarity.rare : Rarity.common);
        expect(sp.isPremium, s.premium);
        expect(sp.growthHoursPerStage, s.growthHours);
        expect(sp.baseCostHigh, 0);
        expect(sp.baseCostLow, 0);
        expect(sp.subscriptionOnly, isFalse);
      });

      test('${s.zhName}：kKnownSpeciesIds + 双语名/图鉴（英文无 CJK、intro ≤8 词）', () {
        expect(kKnownSpeciesIds, contains(s.id));
        expect(speciesNameOrNull(s.id, zh), s.zhName);
        expect(speciesNameOrNull(s.id, en), s.enName);

        final SpeciesLore loreZh = speciesLoreL10n(s.id, zh);
        final SpeciesLore loreEn = speciesLoreL10n(s.id, en);
        expect(loreZh.intro, isNotEmpty);
        expect(loreZh.story, isNotEmpty);
        expect(loreEn.intro, isNotEmpty);
        expect(loreEn.story, isNotEmpty);
        expect(_han.hasMatch(loreEn.intro), isFalse);
        expect(_han.hasMatch(loreEn.story), isFalse);
        expect(loreEn.intro.trim().split(RegExp(r'\s+')).length,
            lessThanOrEqualTo(8));
      });
    }

    test('kKnownSpeciesIds 15 项且与物种表逐项同序', () {
      expect(kKnownSpeciesIds.length, _kExpectedSpeciesCount);
      expect(
        kKnownSpeciesIds,
        kSeedPlantSpecies.map((PlantSpecies s) => s.id).toList(),
      );
    });
  });

  group('B · 静态图 / 成长帧 / 专属音效 / pubspec', () {
    for (final _Spec s in _kSpecies) {
      test('${s.zhName}：7 张静态图存在且为 1440×2000 WebP（无 PNG 残留）', () {
        for (final String suffix in _kStaticSuffixes) {
          final String rel = 'assets/plants/${s.dir}/${s.id}_$suffix.webp';
          _expectFile(rel, webpArea: 1440 * 2000);
          expect(
            File(_abs('assets/plants/${s.dir}/${s.id}_$suffix.png'))
                .existsSync(),
            isFalse,
            reason: 'PNG 不应留在包内',
          );
        }
      });

      test('${s.zhName}：3 段各 27 帧 frame001..027.webp，720×720', () {
        for (final String t in _kTransitions) {
          final String dir = 'assets/fx/grow/${s.dir}/$t';
          for (int i = 1; i <= _kFramesPerTransition; i++) {
            final String name = 'frame${i.toString().padLeft(3, '0')}.webp';
            _expectFile('$dir/$name', webpArea: 720 * 720);
          }
          final List<String> unexpected = Directory(_abs(dir))
              .listSync()
              .whereType<File>()
              .map((File f) => f.path.split(Platform.pathSeparator).last)
              .where((String n) => !RegExp(r'^frame\d{3}\.webp$').hasMatch(n))
              .toList();
          expect(unexpected, isEmpty,
              reason: '$dir 出现非契约文件：$unexpected');
        }
      });

      test('${s.zhName}：3 段专属音效实测 ≈ 4.1s（≥3s 红线）', () {
        for (final String t in _kTransitions) {
          final String rel = 'assets/audio/sfx/grow_${s.dir}_$t.mp3';
          _expectFile(rel);
          final double seconds = _mp3Seconds(File(_abs(rel)).readAsBytesSync());
          expect((seconds - _kAudioSeconds).abs(), lessThan(0.10),
              reason: '$rel 实测 ${seconds.toStringAsFixed(3)}s ≠ 4.1s');
          expect(seconds, greaterThanOrEqualTo(3.0));
        }
      });

      test('${s.zhName}：pubspec 登记静态图目录 + 3 个成长帧叶子目录', () {
        final String pubspec = File(_abs('pubspec.yaml')).readAsStringSync();
        for (final String dir in <String>[
          'assets/plants/${s.dir}/',
          for (final String t in _kTransitions)
            'assets/fx/grow/${s.dir}/$t/',
        ]) {
          expect(pubspec.contains('    - $dir'), isTrue,
              reason: 'pubspec 漏登记叶子目录：$dir');
        }
      });
    }
  });

  group('C · 种子期水培白名单（海葵草 hydro / 另两种 shared）', () {
    test('白名单源码守卫：只有 species_lotus + species_anemone_grass', () {
      final String src = File(_abs(
              'lib/presentation/child/widgets/plant_artwork.dart'))
          .readAsStringSync();
      final int start = src.indexOf('const Set<String> _kAquaticSpeciesIds');
      expect(start, greaterThan(-1), reason: '找不到水培白名单定义');
      final int end = src.indexOf('};', start);
      expect(end, greaterThan(start));
      final String body = src.substring(start, end);
      expect(body.contains("'species_lotus'"), isTrue);
      expect(body.contains("'species_anemone_grass'"), isTrue);
      expect(body.contains("'species_golden_lotus'"), isFalse,
          reason: '地涌金莲不该走水培种子图');
      expect(body.contains("'species_cactus'"), isFalse,
          reason: '仙人掌不该走水培种子图');
    });

    test('海葵草 seed：hydro 两条候选插在通用土培之前（共 7 条）', () {
      final List<String> got = PlantArtCandidates.forPlant(
        speciesId: 'species_anemone_grass',
        stage: 'seed',
        status: 'growing',
        aquatic: true,
      );
      expect(got, <String>[
        'assets/plants/anemone_grass/species_anemone_grass_seed_growing.webp',
        'assets/plants/anemone_grass/species_anemone_grass_seed.webp',
        'assets/plants/anemone_grass/species_anemone_grass.webp',
        'assets/plants/shared/hydro_seed_growing.webp',
        'assets/plants/shared/hydro_seed.webp',
        'assets/plants/shared/shared_seed_growing.webp',
        'assets/plants/shared/shared_seed.webp',
      ]);
      final String? hit = PlantArtCandidates.resolve(
        const <String>{
          'assets/plants/shared/hydro_seed.webp',
          'assets/plants/shared/shared_seed.webp',
        },
        speciesId: 'species_anemone_grass',
        stage: 'seed',
        status: 'growing',
        aquatic: true,
      );
      expect(hit, 'assets/plants/shared/hydro_seed.webp');
    });

    test('地涌金莲 / 仙人掌 seed：仅 5 条土培候选，命中 shared_seed*', () {
      for (final String id in <String>[
        'species_golden_lotus',
        'species_cactus',
      ]) {
        final List<String> got = PlantArtCandidates.forPlant(
          speciesId: id,
          stage: 'seed',
          status: 'dead',
        );
        expect(got, hasLength(5), reason: '$id 默认仍是 5 条土培候选');
        expect(
          got.any((String p) => p.contains('hydro_seed')),
          isFalse,
          reason: '$id 候选链不得出现水培图',
        );
        expect(got.last, 'assets/plants/shared/shared_seed.webp');
        final String? hit = PlantArtCandidates.resolve(
          const <String>{
            'assets/plants/shared/hydro_seed_dead.webp',
            'assets/plants/shared/shared_seed_dead.webp',
          },
          speciesId: id,
          stage: 'seed',
          status: 'dead',
        );
        expect(hit, 'assets/plants/shared/shared_seed_dead.webp',
            reason: '$id 必须命中通用土培种子图');
      }
    });

    test('水培例外只在 seed 阶段生效；3 张 shared 水培图存在（1200×2000 legacy）', () {
      expect(
        PlantArtCandidates.forPlant(
          speciesId: 'species_anemone_grass',
          stage: 'adult',
          status: 'bloomed',
          aquatic: true,
        ),
        hasLength(5),
        reason: '非 seed 阶段不插入水培候选',
      );
      for (final String name in <String>[
        'hydro_seed.webp',
        'hydro_seed_wilting.webp',
        'hydro_seed_dead.webp',
      ]) {
        _expectFile('assets/plants/shared/$name', webpArea: 1200 * 2000);
      }
      // 宪法 C20：没有任何物种专属种子图。
      final List<String> speciesSeedFiles = Directory(_abs('assets/plants'))
          .listSync(recursive: true)
          .whereType<File>()
          .map((File f) => f.path.split(Platform.pathSeparator).last)
          .where((String n) => n.startsWith('species_') && n.contains('_seed'))
          .toList();
      expect(speciesSeedFiles, isEmpty,
          reason: '出现物种专属种子图，违反 C20：$speciesSeedFiles');
    });
  });
}

/// 本批一种植物的独立期望值表。
class _Spec {
  const _Spec({
    required this.id,
    required this.dir,
    required this.zhName,
    required this.enName,
    required this.premium,
    required this.growthHours,
  });

  final String id;
  final String dir;
  final String zhName;
  final String enName;
  final bool premium;
  final int growthHours;
}

/// 直读 WebP 头，返回画布宽×高（支持 VP8 / VP8L / VP8X）。
int _webpArea(File f) {
  final RandomAccessFile raf = f.openSync();
  final List<int> b;
  try {
    b = raf.readSync(30);
  } finally {
    raf.closeSync();
  }
  if (String.fromCharCodes(b.sublist(0, 4)) != 'RIFF' ||
      String.fromCharCodes(b.sublist(8, 12)) != 'WEBP') {
    throw FormatException('非 WebP：$f');
  }
  switch (String.fromCharCodes(b.sublist(12, 16))) {
    case 'VP8 ':
      return ((b[26] | (b[27] << 8)) & 0x3FFF) *
          ((b[28] | (b[29] << 8)) & 0x3FFF);
    case 'VP8L':
      final int bits = b[21] | (b[22] << 8) | (b[23] << 16) | (b[24] << 24);
      return ((bits & 0x3FFF) + 1) * (((bits >> 14) & 0x3FFF) + 1);
    case 'VP8X':
      return ((b[24] | (b[25] << 8) | (b[26] << 16)) + 1) *
          ((b[27] | (b[28] << 8) | (b[29] << 16)) + 1);
    default:
      throw FormatException('未支持的 WebP chunk：$f');
  }
}

/// 逐 MPEG 帧累加时长（CBR / VBR 通用；只支持 44.1kHz 的 MPEG1 Layer III，
/// 与本批 9 段 mp3 规格一致）。解析不到帧头直接抛 [FormatException]。
double _mp3Seconds(List<int> bytes) {
  int pos = 0;
  if (bytes.length >= 10 &&
      bytes[0] == 0x49 &&
      bytes[1] == 0x44 &&
      bytes[2] == 0x33) {
    pos = 10 +
        ((bytes[6] & 0x7F) << 21) +
        ((bytes[7] & 0x7F) << 14) +
        ((bytes[8] & 0x7F) << 7) +
        (bytes[9] & 0x7F);
  }
  const List<int> bitrates = <int>[
    0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0,
  ];
  const List<int> sampleRates = <int>[44100, 48000, 32000, 0];

  int? bitrate;
  int? sampleRate;
  int frames = 0;
  while (pos + 4 <= bytes.length) {
    if (bytes[pos] != 0xFF || (bytes[pos + 1] & 0xE0) != 0xE0) {
      pos++;
      continue;
    }
    final int h = (bytes[pos] << 24) |
        (bytes[pos + 1] << 16) |
        (bytes[pos + 2] << 8) |
        bytes[pos + 3];
    final int version = (h >> 19) & 0x3;
    final int layer = (h >> 17) & 0x3;
    final int bi = (h >> 12) & 0xF;
    final int si = (h >> 10) & 0x3;
    if (version != 3 || layer != 1 || bi == 0 || bi == 15 || si == 3) {
      pos++;
      continue;
    }
    bitrate = bitrates[bi] * 1000;
    sampleRate = sampleRates[si];
    final int frameLength =
        (1152 ~/ 8) * bitrate ~/ sampleRate + ((h >> 9) & 0x1);
    if (frameLength <= 4 || pos + frameLength > bytes.length) break;
    pos += frameLength;
    frames++;
  }
  if (sampleRate == null || frames == 0) {
    throw const FormatException('未找到合法 MPEG1 Layer III 帧头');
  }
  return frames * 1152 / sampleRate;
}
