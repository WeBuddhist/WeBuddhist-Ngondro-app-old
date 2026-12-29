/// The page Home opens a counted practice at.
enum PracticeEntry {
  practice({}),

  /// Closes after adding.
  addByHand({'add': '1'}),

  /// Closes after saving.
  edit({'edit': '1'});

  const PracticeEntry(this.query);

  factory PracticeEntry.of(Map<String, String> query) => switch (query) {
    {'edit': '1'} => edit,
    {'add': '1'} => addByHand,
    _ => practice,
  };

  /// In the address of the page.
  final Map<String, String> query;
}
