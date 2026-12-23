import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Model for a location on the map
class MapLocation {
  final LatLng point;
  final String? name;

  const MapLocation({
    required this.point,
    this.name,
  });
}

class MapCard extends StatelessWidget {
  final String? title;
  final String? infoTitle;
  final String? infoDetail;
  final String? insight;
  final List<MapLocation> locations;
  final bool isDetail;

  MapCard({
    super.key,
    this.title,
    this.infoTitle,
    this.infoDetail,
    this.insight,
    this.locations = const [],
    this.isDetail = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTitle = title ?? UserStorage.l10n.footprintMap;
    if (isDetail) {
      return _buildDetailCard(context, effectiveTitle);
    }
    return _buildListCard(context, effectiveTitle);
  }

  Widget _buildListCard(BuildContext context, String effectiveTitle) {
    // Filter invalid locations
    final validLocations = locations.where((loc) {
      // Basic range check for Lat/Lng
      return loc.point.latitude.isFinite &&
          loc.point.longitude.isFinite &&
          loc.point.latitude.abs() <= 90 &&
          loc.point.longitude.abs() <= 180;
    }).toList();

    // Use WGS-84 coordinates directly (OSM tiles use WGS-84)
    final hasLocations = validLocations.isNotEmpty;

    final initialCenter = hasLocations
        ? validLocations.first.point
        : const LatLng(31.2304, 121.4737); // Shanghai (approx)

    // Conditional info panel: show if at least one info field is present
    final showInfo = (infoTitle != null && infoTitle!.isNotEmpty) ||
        (infoDetail != null && infoDetail!.isNotEmpty);

    return AppSurface(
      height: 200,
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.zero,
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s24),
      border: Border.all(color: AppColors.background),
      boxShadow: [
          BoxShadow(
            color: AppColors.shadowCard,
            blurRadius: 16,
            offset: const Offset(0, 2),
          ),
        ],
      child: Stack(
        children: [
          IgnorePointer(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: initialCenter,
                initialZoom: 11,
                // Disable interaction in list view to prevent conflict with scrolling
                // Only use bounds fit if we have multiple points to avoid infinite zoom on single point
                initialCameraFit: (hasLocations && validLocations.length > 1)
                    ? CameraFit.bounds(
                        bounds: LatLngBounds.fromPoints(
                            validLocations.map((e) => e.point).toList()),
                        padding: const EdgeInsets.all(AppSpacing.s50),
                      )
                    : null,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.colorlab.color',
                ),
                MarkerLayer(
                  markers: validLocations
                      .map((location) => Marker(
                            point: location.point,
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.location_on,
                              color: AppColors.primary, // Unified color for now
                              size: AppControlSizes.s40,
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          // Title overlay
          Positioned(
            top: 16,
            left: 16,
            child: AppSurface(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12, vertical: AppSpacing.s6),
              color: AppColors.cardBackground.withValues(alpha: 0.9),
              radius: BorderRadius.circular(AppRadius.s20),
              boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.map,
                    size: AppControlSizes.iconSm,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Flexible(
                    child: Text(
                      effectiveTitle,
                      style: AppTextStyles.size12.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom info card
          if (showInfo)
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: AppSurface(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s16),
                boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowLight,
                      blurRadius: 16,
                      offset: const Offset(0, 2),
                    ),
                  ],
                child: Row(
                  children: [
                    AppSurface(
                      width: 40,
                      height: 40,
                      padding: EdgeInsets.zero,
                      color: AppColors.iconBgLight,
                      radius: BorderRadius.circular(AppRadius.s12),
                      child: Icon(
                        Icons.location_on_outlined,
                        color: AppColors.accentBlue,
                        size: AppControlSizes.iconMd,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (infoTitle != null && infoTitle!.isNotEmpty)
                            Text(
                              infoTitle!,
                              style: AppTextStyles.size11.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500),
                            ),
                          if (infoTitle != null &&
                              infoTitle!.isNotEmpty &&
                              infoDetail != null &&
                              infoDetail!.isNotEmpty)
                            const SizedBox(height: AppSpacing.s1),
                          if (infoDetail != null && infoDetail!.isNotEmpty)
                            Text(
                              infoDetail!,
                              style: AppTextStyles.size15.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: AppColors.textTertiary,
                      size: AppControlSizes.s18,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(BuildContext context, String effectiveTitle) {
    // Filter invalid locations
    final validLocations = locations.where((loc) {
      return loc.point.latitude.isFinite &&
          loc.point.longitude.isFinite &&
          loc.point.latitude.abs() <= 90 &&
          loc.point.longitude.abs() <= 180;
    }).toList();

    // Use WGS-84 coordinates directly (OSM tiles use WGS-84)
    final hasLocations = validLocations.isNotEmpty;

    final initialCenter = hasLocations
        ? validLocations.first.point
        : const LatLng(31.2304, 121.4737);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rich Info Section
        if (infoTitle != null || infoDetail != null) ...[
          AppSurface(
            padding: const EdgeInsets.all(AppSpacing.s16),
            color: AppColors.background,
            radius: BorderRadius.circular(AppRadius.s16),
            border: Border.all(color: AppColors.border),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSurface(
                  width: 48,
                  height: 48,
                  padding: EdgeInsets.zero,
                  color: AppColors.iconBgLight,
                  radius: BorderRadius.circular(AppRadius.s12),
                  child: Icon(
                    Icons.map_outlined,
                    color: AppColors.primary,
                    size: AppControlSizes.iconLg,
                  ),
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (infoTitle != null)
                        Text(
                          infoTitle!,
                          style: AppTextStyles.size14.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600),
                        ),
                      if (infoDetail != null) ...[
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          infoDetail!,
                          style: AppTextStyles.size18.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              height: 1.4),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s24),
        ],

        // Expanded Map View
        AppSurface(
          height: 240,
          clipBehavior: Clip.antiAlias,
          padding: EdgeInsets.zero,
          color: AppColors.cardBackground,
          radius: BorderRadius.circular(AppRadius.s24),
          border: Border.all(color: AppColors.background),
          boxShadow: [
              BoxShadow(
                color: AppColors.shadowCard,
                blurRadius: 16,
                offset: const Offset(0, 2),
              ),
            ],
          child: FlutterMap(
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: 11,
              // Enable full interaction in detail view
              // Only use bounds fit if we have multiple points to avoid infinite zoom on single point
              initialCameraFit: (hasLocations && validLocations.length > 1)
                  ? CameraFit.bounds(
                      bounds: LatLngBounds.fromPoints(
                          validLocations.map((e) => e.point).toList()),
                      padding: const EdgeInsets.all(AppSpacing.s50),
                    )
                  : null,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.colorlab.color',
              ),
              MarkerLayer(
                markers: validLocations
                    .map((location) => Marker(
                          point: location.point,
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.location_on,
                            color: AppColors.primary,
                            size: AppControlSizes.s40,
                          ),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),

        // Coordinate List
        if (validLocations.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s24),
          Text(
            UserStorage.l10n.waypointPlaces,
            style: AppTextStyles.size17.copyWith(
                fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.s12),
          ...validLocations.asMap().entries.map((entry) {
            final index = entry.key;
            final location = entry.value;
            final name = location.name ?? UserStorage.l10n.unknownPlace;

            return AppSurface(
              margin: const EdgeInsets.only(bottom: AppSpacing.s8),
              padding: const EdgeInsets.all(AppSpacing.s12),
              color: AppColors.cardBackground,
              radius: BorderRadius.circular(AppRadius.s12),
              border: Border.all(color: AppColors.background),
              child: Row(
                children: [
                  AppSurface(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    padding: EdgeInsets.zero,
                    color: AppColors.background,
                    radius: BorderRadius.circular(AppRadius.s12),
                    child: Text(
                      '${index + 1}',
                      style: AppTextStyles.size12.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Text(
                      name,
                      style: AppTextStyles.size15.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ],
    );
  }
}
