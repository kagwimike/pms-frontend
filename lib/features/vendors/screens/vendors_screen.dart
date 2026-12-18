import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../providers/chat_provider.dart';
import '../../../screens/communication/chat_detail_screen.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_helper.dart';
import '../dialogs/delete_vendor_dialog.dart';
import '../dialogs/vendor_editor_dialog.dart';
import '../models/vendor_record.dart';
import '../providers/vendors_provider.dart';
import '../widgets/vendor_card.dart';

class VendorsScreen extends StatelessWidget {
  const VendorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VendorsProvider()..load(),
      child: const _VendorsView(),
    );
  }
}

class _VendorsView extends StatelessWidget {
  const _VendorsView();

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    return Padding(
      padding: EdgeInsets.all(isSmall ? 16 : 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Vendors',
                        style: GoogleFonts.bricolageGrotesque(
                            fontSize: isSmall ? 22 : 26,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.navy)),
                    const SizedBox(height: 4),
                    Text('Manage maintenance vendors and contractors',
                        style: GoogleFonts.dmSans(
                            fontSize: isSmall ? 12 : 14,
                            color: AppTheme.mutedText)),
                  ])),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => _showEditor(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Vendor'),
                style: AppTheme.actionButtonStyle,
              ),
            ]),
        const SizedBox(height: 24),
        Expanded(child: _content(context)),
      ]),
    );
  }

  Future<void> _showEditor(BuildContext context, [VendorRecord? vendor]) async {
    final provider = context.read<VendorsProvider>();
    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => VendorEditorDialog(vendor: vendor),
    );
    if (result == true && context.mounted) await provider.load();
  }

  Future<void> _delete(BuildContext context, VendorRecord vendor) async {
    final confirmed = await DeleteVendorDialog.show(context, vendor);
    if (!confirmed || !context.mounted) return;
    final provider = context.read<VendorsProvider>();
    final deleted = await provider.delete(vendor);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(deleted ? 'Vendor deleted' : 'Failed to delete vendor'),
      backgroundColor: deleted ? Colors.green : Colors.red,
    ));
  }

  Future<void> _message(BuildContext context, VendorRecord vendor) async {
    final chat = context.read<ChatProvider>();
    final session =
        await chat.startChatWithVendor(vendor.id, vendorName: vendor.name);
    if (!context.mounted || session == null) return;
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => ChatDetailScreen(session: session)));
  }

  Widget _content(BuildContext context) {
    final provider = context.watch<VendorsProvider>();
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.teal));
    }
    if (provider.error != null) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.error_outline, color: Colors.red.shade300, size: 48),
        const SizedBox(height: 16),
        Text(provider.error!, style: TextStyle(color: Colors.red.shade700)),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.read<VendorsProvider>().load(),
          child: const Text('Retry'),
        ),
      ]));
    }
    if (provider.vendors.isEmpty) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.engineering_outlined,
            size: 64, color: AppTheme.mutedText.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        Text('No vendors added',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: 20, color: AppTheme.navy)),
        const SizedBox(height: 8),
        Text('Add vendors to handle maintenance requests.',
            style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
      ]));
    }

    return ListView.builder(
      itemCount: provider.vendors.length,
      itemBuilder: (_, index) {
        final vendor = provider.vendors[index];
        return VendorCard(
          vendor: vendor,
          onEdit: () => _showEditor(context, vendor),
          onDelete: () => _delete(context, vendor),
          onMessage: () => _message(context, vendor),
        );
      },
    );
  }
}
