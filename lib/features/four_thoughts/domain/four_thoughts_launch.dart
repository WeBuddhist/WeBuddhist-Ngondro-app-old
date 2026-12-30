import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';

/// PLACEHOLDER TEXT like [fourThoughts], and kept out of the ARB files for the
/// same reason. One short line for each of them, in their order, for the
/// launch screen. The longer ones break where a pause falls, so that no word
/// is left alone on the second line.
const fourThoughtsLaunchLines = [
  'This precious human life\nis hard to find.',
  'Death comes without warning.',
  'My actions shape what follows.',
  'Samsara brings\nno lasting happiness.',
];

/// The thought the next launch shows, after [last]: the four in order, round
/// and round, from the first on a new install.
int nextLaunchThought(int? last) =>
    last == null ? 0 : (last + 1) % fourThoughts.length;

/// What the launch screen says for the thought at [index]. The thoughts exist
/// only in Tibetan and English: Tibetan reads the heading Home shows, every
/// other language the English line.
String launchThought(int index, {required bool tibetan}) {
  final i = index % fourThoughts.length;
  return tibetan ? fourThoughts[i].heading : fourThoughtsLaunchLines[i];
}
