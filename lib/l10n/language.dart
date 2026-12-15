import 'package:material_ui/material_ui.dart';

class Language extends InheritedWidget {
  const Language({
    super.key,
    required this.filipino,
    required this.toggle,
    required super.child,
  });
  final bool filipino;
  final VoidCallback toggle;
  static Language of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Language>()!;
  String call(String english, String fil) => filipino ? fil : english;
  String get newSale => call('New Sale', 'Bagong benta');
  String get review => call('Review & Pay', 'Suriin at bayaran');
  String get change => call('Change', 'Sukli');
  String get total => call('Total', 'Kabuuan');
  String get cash => call('Cash received', 'Natanggap');
  @override
  bool updateShouldNotify(Language oldWidget) => oldWidget.filipino != filipino;
}
