import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../config.dart';
import '../../../theme/app_theme.dart';
import '../models/property_record.dart';

class PropertyDetailsScreen extends StatelessWidget {
  const PropertyDetailsScreen({super.key, required this.property});

  final PropertyRecord property;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(property.name,
            style: GoogleFonts.bricolageGrotesque(
                color: AppTheme.navy, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.navy),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _images(),
            const SizedBox(height: 24),
            _titleAndStatus(),
            const SizedBox(height: 8),
            _location(),
            const SizedBox(height: 24),
            Text('Description',
                style: GoogleFonts.bricolageGrotesque(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.navy)),
            const SizedBox(height: 8),
            Text(
                property.description.isNotEmpty
                    ? property.description
                    : 'No description provided.',
                style: GoogleFonts.dmSans(
                    fontSize: 15,
                    color: AppTheme.navy.withValues(alpha: 0.8),
                    height: 1.5)),
            const SizedBox(height: 32),
            Text('Property Details',
                style: GoogleFonts.bricolageGrotesque(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.navy)),
            const SizedBox(height: 16),
            Wrap(spacing: 16, runSpacing: 16, children: [
              _DetailChip(
                  Icons.category_outlined, 'Type', property.propertyType),
              _DetailChip(Icons.door_sliding_outlined, 'Total Units',
                  property.totalUnits),
            ]),
            const SizedBox(height: 32),
            Text('Amenities',
                style: GoogleFonts.bricolageGrotesque(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.navy)),
            const SizedBox(height: 16),
            if (property.amenities.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: property.amenities.map((item) {
                  final name = item is Map
                      ? item['name']?.toString() ?? ''
                      : item.toString();
                  return Chip(
                    label: Text(name,
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w500)),
                    backgroundColor: AppTheme.teal.withValues(alpha: 0.1),
                    side: BorderSide.none,
                  );
                }).toList(),
              )
            else
              Text('No amenities listed.',
                  style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
          ],
        ),
      ),
    );
  }

  Widget _images() {
    if (property.images.isEmpty) {
      return Container(
        height: 250,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.home_work_outlined,
            size: 64, color: Colors.grey.shade400),
      );
    }

    return SizedBox(
      height: 250,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: property.images.length,
        itemBuilder: (_, index) {
          final item = property.images[index];
          final name =
              item is Map ? item['image']?.toString() : item.toString();
          return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                '${AppConfig.apiBaseUrl.replaceFirst('/api', '')}/media/$name',
                width: 300,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 300,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _titleAndStatus() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(
          child: Text(property.name,
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy))),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: property.isActive
              ? Colors.green.withValues(alpha: 0.1)
              : Colors.orange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(property.status,
            style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: property.isActive
                    ? Colors.green.shade700
                    : Colors.orange.shade700)),
      ),
    ]);
  }

  Widget _location() {
    return Row(children: [
      const Icon(Icons.location_on_outlined,
          color: AppTheme.mutedText, size: 18),
      const SizedBox(width: 8),
      Expanded(
          child: Text(
        '${property.address}, ${property.city}, ${property.country}',
        style: GoogleFonts.dmSans(fontSize: 16, color: AppTheme.mutedText),
      )),
    ]);
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: AppTheme.teal, size: 20),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style:
                  GoogleFonts.dmSans(fontSize: 12, color: AppTheme.mutedText)),
          Text(value,
              style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy)),
        ]),
      ]),
    );
  }
}
