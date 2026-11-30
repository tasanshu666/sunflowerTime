/// 独立验收（2026-11-30 火焰花接入）：**火焰花 species_flame_flower** + 水培种子盆。
///
/// ## 立场
/// 期望值独立写死（15 物种、普通档 240h、7 张静态图、3 段 ×27 帧、3 段 4.1s
/// 专属音效），不从实现常量反推；同时查纯函数契约、磁盘真实素材与 pubspec 登记。
/// 只钉「文件存在 / 画布尺寸 / 命名 / 时长 / 候选优先级」，**不写死像素值**。
library qa_new_species_flame_flower_test;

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

const String _kSpeciesId = 'species_flame_flower';
const String _kDir = 'flame_flower';
const String _kZhName = '火焰花';
const String _kEnName = 'Flame Flower';
const int _kExpectedSpeciesCount = 15;
const int _kCommonGrowthHours = 240;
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

  group('A · 物种表 / i18n / 定价档位', () {
    test('kSeedPlantSpecies：15 种，火焰花仍是第 12 项且为普通档', () {
      const List<PlantSpecies> all = kSeedPlantSpecies;
      expect(all.length, _kExpectedSpeciesCount);
      // 2026-11-30 第二批（地涌金莲 / 仙人掌 / 海葵草）追加在火焰花之后。
      expect(all[11].id, _kSpeciesId);
      expect(all.where((PlantSpecies s) => s.id == _kSpeciesId), hasLength(1));
      final PlantSpecies sp =
          all.firstWhere((PlantSpecies s) => s.id == _kSpeciesId);
      expect(sp.name, _kZhName, reason: 'name 仍是落库基线中文');
      expect(sp.rarity, Rarity.common);
      expect(sp.isPremium, isFalse);
      expect(sp.growthHoursPerStage, _kCommonGrowthHours);
      expect(sp.baseCostHigh, 0);
      expect(sp.baseCostLow, 0);
      expect(sp.subscriptionOnly, isFalse);
      // 本批 3 种入表后：普通 7 / 精英 8。
      expect(all.where((PlantSpecies s) => s.isPremium).length, 8);
      expect(all.where((PlantSpecies s) => !s.isPremium).length, 7);
    });

    test('双语名与图鉴文案命中，英文不含 CJK', () {
      expect(kKnownSpeciesIds, contains(_kSpeciesId));
      expect(speciesNameOrNull(_kSpeciesId, zh), _kZhName);
      expect(speciesNameOrNull(_kSpeciesId, en), _kEnName);
      final SpeciesLore loreZh = speciesLoreL10n(_kSpeciesId, zh);
      final SpeciesLore loreEn = speciesLoreL10n(_kSpeciesId, en);
      expect(loreZh.intro, isNotEmpty);
      expect(loreZh.story, isNotEmpty);
      expect(loreEn.intro, isNotEmpty);
      expect(loreEn.story, isNotEmpty);
      expect(_han.hasMatch(loreEn.intro), isFalse);
      expect(_han.hasMatch(loreEn.story), isFalse);
      expect(loreEn.intro.trim().split(RegExp(r'\s+')).length,
          lessThanOrEqualTo(8));
    });
  });

  group('B · 静态图 / 成长帧 / 专属音效落盘', () {
    test('7 张静态图存在且为 1440×2000 WebP（无 PNG 残留）', () {
      for (final String suffix in _kStaticSuffixes) {
        _expectFile('assets/plants/$_kDir/${_kSpeciesId}_$suffix.webp',
            webpArea: 1440 * 2000);
        expect(
          File(_abs('assets/plants/$_kDir/${_kSpeciesId}_$suffix.png'))
              .existsSync(),
          isFalse,
          reason: 'PNG 不应留在包内',
        );
      }
    });

    test('3 段各 27 帧：frame001..027.webp，720×720', () {
      for (final String t in _kTransitions) {
        final String dir = 'assets/fx/grow/$_kDir/$t';
        for (int i = 1; i <= _kFramesPerTransition; i++) {
          final String name =
              'frame${i.toString().padLeft(3, '0')}.webp';
          _expectFile('$dir/$name', webpArea: 720 * 720);
        }
        final List<String> unexpected = Directory(_abs(dir))
            .listSync()
            .whereType<File>()
            .map((File f) => f.path.split(Platform.pathSeparator).last)
            .where((String n) => !RegExp(r'^frame\d{3}\.webp$').hasMatch(n))
            .toList();
        expect(unexpected, isEmpty, reason: '$dir 出现非契约文件：$unexpected');
      }
    });

    test('3 段专属音效存在且实测 ≈ 4.1s（≥3s 红线）', () {
      for (final String t in _kTransitions) {
        final String rel = 'assets/audio/sfx/grow_${_kDir}_$t.mp3';
        _expectFile(rel);
        final double seconds = _mp3Seconds(File(_abs(rel)).readAsBytesSync());
        expect((seconds - _kAudioSeconds).abs(), lessThan(0.10),
            reason: '$rel 实测 ${seconds.toStringAsFixed(3)}s ≠ 4.1s');
        expect(seconds, greaterThanOrEqualTo(3.0));
      }
    });

    test('pubspec 登记静态图目录与 3 个成长帧叶子目录', () {
      final String pubspec = File(_abs('pubspec.yaml')).readAsStringSync();
      for (final String dir in <String>[
        'assets/plants/$_kDir/',
        for (final String t in _kTransitions) 'assets/fx/grow/$_kDir/$t/',
      ]) {
        expect(pubspec.contains('    - $dir'), isTrue,
            reason: 'pubspec 漏登记叶子目录：$dir');
      }
    });
  });

  group('C · 水培种子盆候选优先级（宪法 C20 仍成立）', () {
    test('水培物种 seed 阶段：hydro 两条候选插在通用土培之前', () {
      final List<String> got = PlantArtCandidates.forPlant(
        speciesId: 'species_lotus',
        stage: 'seed',
        status: 'growing',
        aquatic: true,
      );
      expect(got, <String>[
        'assets/plants/lotus/species_lotus_seed_growing.webp',
        'assets/plants/lotus/species_lotus_seed.webp',
        'assets/plants/lotus/species_lotus.webp',
        'assets/plants/shared/hydro_seed_growing.webp',
        'assets/plants/shared/hydro_seed.webp',
        'assets/plants/shared/shared_seed_growing.webp',
        'assets/plants/shared/shared_seed.webp',
      ]);
    });

    test('默认（含火焰花）候选链零变化；aquatic 非 seed 阶段也不插入水培', () {
      for (final String id in <String>[_kSpeciesId, 'species_rafflesia']) {
        expect(
          PlantArtCandidates.forPlant(
              speciesId: id, stage: 'seed', status: 'dead'),
          hasLength(5),
          reason: '$id 默认仍是 5 条土培候选',
        );
        expect(
          PlantArtCandidates.forPlant(
                  speciesId: id, stage: 'seed', status: 'dead')
              .any((String p) => p.contains('hydro_seed')),
          isFalse,
        );
      }
      expect(
        PlantArtCandidates.forPlant(
          speciesId: 'species_lotus',
          stage: 'adult',
          status: 'bloomed',
          aquatic: true,
        ),
        hasLength(5),
        reason: '水培例外只在 seed 阶段生效',
      );
    });

    test('3 张 shared 水培图存在且为 1200×2000 legacy 画布', () {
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
          .where((String n) =>
              n.startsWith('species_') && n.contains('_seed'))
          .toList();
      expect(speciesSeedFiles, isEmpty,
          reason: '出现物种专属种子图，违反 C20：$speciesSeedFiles');
    });
  });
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
/// 与本批 3 段 mp3 规格一致）。解析不到帧头直接抛 [FormatException]。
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
