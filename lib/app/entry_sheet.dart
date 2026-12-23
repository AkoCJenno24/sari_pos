part of 'design.dart';

/// Keep short POS forms reachable when the keyboard covers the lower screen.
Future<T?> showEntrySheet<T>(BuildContext context, {required Widget child}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 480),
    backgroundColor: context.colors.surface,
    builder: (sheet) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: child,
        ),
      ),
    ),
  );
}

class EntryForm extends StatelessWidget {
  const EntryForm({
    super.key,
    required this.fields,
    required this.submitKey,
    required this.label,
    required this.onSubmit,
  });
  final List<Widget> fields;
  final Key submitKey;
  final String label;
  final VoidCallback onSubmit;
  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: fields,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    t('Cancel', 'Kanselahin'),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              gap,
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: submitKey,
                  onPressed: onSubmit,
                  child: Text(label, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
