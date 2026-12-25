import 'package:falletter_mobile_v2/core/components/gradient/gradient_icon.dart';
import 'package:falletter_mobile_v2/core/constants/color.dart';
import 'package:falletter_mobile_v2/core/constants/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BottomNavItem extends StatelessWidget {
  final IconData? icon;
  final String? svgAsset;
  final String label;
  final bool isSelected;
  final Gradient gradient;
  final VoidCallback onTap;
  final bool showBadge;

  const BottomNavItem({
    super.key,
    this.icon,
    this.svgAsset,
    required this.label,
    required this.isSelected,
    required this.gradient,
    required this.onTap,
    this.showBadge = false,
  });

  Widget _buildIcon() {
    if (svgAsset != null) {
      final svg = SvgPicture.asset(
        svgAsset!,
        width: 24,
        height: 24,
        colorFilter: ColorFilter.mode(
          isSelected ? Colors.white : FalletterColor.gray700,
          BlendMode.srcIn,
        ),
      );
      if (isSelected) {
        return ShaderMask(
          shaderCallback: (bounds) => gradient.createShader(bounds),
          child: svg,
        );
      }
      return svg;
    }

    return isSelected
        ? CustomGradientIcon(
            icon: icon!,
            gradient: gradient,
            fill: 1,
          )
        : Icon(
            icon,
            color: FalletterColor.gray700,
            fill: 1,
          );
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.topRight,
              children: [
                _buildIcon(),
                if (showBadge)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: FalletterColor.error,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            isSelected
                ? ShaderMask(
              shaderCallback: (bounds) =>
                  gradient.createShader(bounds),
              child: Text(
                label,
                style: FalletterTextStyle.body3.copyWith(
                  color: Colors.white,
                ),
              ),
            )
                : Text(
              label,
              style: FalletterTextStyle.body3.copyWith(
                color: FalletterColor.gray700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}