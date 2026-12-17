import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_helper.dart';
import '../dialogs/add_property_dialog.dart';
import '../dialogs/delete_property_dialog.dart';
import '../dialogs/edit_property_dialog.dart';
import '../models/property_record.dart';
import '../providers/properties_provider.dart';
import '../widgets/property_card.dart';
import 'property_details_screen.dart';

class PropertiesScreen extends StatelessWidget {
  const PropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PropertiesProvider()..load(),
      child: const _PropertiesView(),
    );
  }
}

class _PropertiesView extends StatelessWidget {
  const _PropertiesView();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 400;
    return Padding(
      padding: EdgeInsets.all(isSmall ? 16 : 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _header(context, isSmall),
        SizedBox(height: isSmall ? 16 : 28),
        Expanded(child: _content(context, isSmall)),
      ]),
    );
  }

  Widget _header(BuildContext context, bool isSmall) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Properties',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: isSmall ? 22 : 26,
                fontWeight: FontWeight.w700,
                color: AppTheme.navy)),
        const SizedBox(height: 4),
        Text('Manage your property portfolio',
            style: GoogleFonts.dmSans(
                fontSize: isSmall ? 12 : 14, color: AppTheme.mutedText)),
      ])),
      const SizedBox(width: 16),
      ElevatedButton.icon(
        onPressed: () => _showAdd(context),
        icon: const Icon(Icons.add, size: 18),
        label: Text(isSmall ? 'Add' : 'Add Property'),
        style: AppTheme.actionButtonStyle,
      ),
    ]);
  }

  Future<void> _showAdd(BuildContext context) async {
    final provider = context.read<PropertiesProvider>();
    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => const AddPropertyDialog(),
    );
    if (result == true && context.mounted) await provider.load();
  }

  Widget _content(BuildContext context, bool isSmall) {
    final provider = context.watch<PropertiesProvider>();
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.teal));
    }
    if (provider.error != null) return _error(context, provider.error!);
    if (provider.properties.isEmpty) return _empty(context);

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 400) {
        return ListView.builder(
          itemCount: provider.properties.length,
          itemBuilder: (_, index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              height: 295,
              child: _card(context, provider.properties[index]),
            ),
          ),
        );
      }
      return GridView.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 400,
          mainAxisExtent: isSmall ? 285 : 295,
          crossAxisSpacing: isSmall ? 12 : 20,
          mainAxisSpacing: isSmall ? 12 : 20,
        ),
        itemCount: provider.properties.length,
        itemBuilder: (_, index) => _card(context, provider.properties[index]),
      );
    });
  }

  Widget _card(BuildContext context, PropertyRecord property) {
    return PropertyCard(
      property: property,
      onOpen: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PropertyDetailsScreen(property: property),
        ),
      ),
      onEdit: () => _edit(context, property),
      onDelete: () => _delete(context, property),
    );
  }

  Future<void> _edit(BuildContext context, PropertyRecord property) async {
    final provider = context.read<PropertiesProvider>();
    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => EditPropertyDialog(property: property),
    );
    if (result == true && context.mounted) await provider.load();
  }

  Future<void> _delete(BuildContext context, PropertyRecord property) async {
    final confirmed = await DeletePropertyDialog.show(context, property);
    if (!confirmed || !context.mounted) return;

    final provider = context.read<PropertiesProvider>();
    final deleted = await provider.deleteProperty(property);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(deleted ? 'Property deleted' : 'Failed to delete property'),
      backgroundColor: deleted ? Colors.green : Colors.red,
    ));
  }

  Widget _error(BuildContext context, String message) {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, color: Colors.red.shade300, size: 48),
      const SizedBox(height: 16),
      Text(message,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.red.shade700)),
      const SizedBox(height: 16),
      ElevatedButton(
        onPressed: () => context.read<PropertiesProvider>().load(),
        child: const Text('Retry'),
      ),
    ]));
  }

  Widget _empty(BuildContext context) {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.home_work_outlined,
          size: 64, color: AppTheme.mutedText.withValues(alpha: 0.3)),
      const SizedBox(height: 16),
      Text('No properties found',
          style: GoogleFonts.bricolageGrotesque(
              fontSize: 20, color: AppTheme.navy)),
      const SizedBox(height: 8),
      Text('Get started by adding your first property.',
          textAlign: TextAlign.center,
          style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
    ]));
  }
}
