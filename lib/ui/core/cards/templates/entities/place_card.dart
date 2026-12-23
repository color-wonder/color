import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

class PlaceCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const PlaceCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String name = data['name'] ?? 'Place';
    final String address = data['address'] ?? '';
    final double? lat = (data['latitude'] ?? data['lat']) as double?;
    final double? lng = (data['longitude'] ?? data['lng']) as double?;
    final bool hasCoordinates = lat != null && lng != null;

    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Map Preview — only show when coordinates exist
          if (hasCoordinates)
            SizedBox(
              height: AppSpacing.s140,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(AppRadius.s16)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildMap(lat, lng),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTextStyles.size17.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary),
                      ),
                      if (address.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.s6),
                          child: Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: AppControlSizes.s14, color: AppColors.textSecondary),
                              const SizedBox(width: AppSpacing.s4),
                              Expanded(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ShaderMask(
                                    shaderCallback: (Rect bounds) {
                                      return LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          AppColors.cardBackground,
                                          AppColors.cardBackground,
                                          AppColors.cardBackground,
                                          Colors.transparent
                                        ],
                                        stops: const [0.0, 0.8, 0.9, 1.0],
                                      ).createShader(bounds);
                                    },
                                    blendMode: BlendMode.dstIn,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      child: Row(
                                        children: [
                                          Text(
                                            address,
                                            style: AppTextStyles.size13
                                                .copyWith(
                                                    color:
                                                        AppColors.textSecondary,
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          const SizedBox(width: AppSpacing.s16),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text('📍', style: AppTextStyles.size18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(double? lat, double? lng) {
    // Caller guarantees lat/lng are non-null via _hasCoordinates check
    final point = LatLng(lat!, lng!);

    return FlutterMap(
      options: MapOptions(
        initialCenter: point,
        initialZoom: 14,
        interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.none), // Static preview
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.colorlab.color',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: point,
              width: 40,
              height: 40,
              child: Icon(
                Icons.location_on,
                color: AppColors.danger,
                size: AppControlSizes.s40,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
