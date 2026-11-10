import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/widgets/product_card_shimmer.dart';

class ProductGridShimmer extends StatelessWidget {
  final int itemCount;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;

  const ProductGridShimmer({
    super.key,
    this.itemCount = 4,
    this.shrinkWrap = false,
    this.physics,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding ?? EdgeInsets.symmetric(horizontal: context.horizontalPadding, vertical: 16),
      shrinkWrap: shrinkWrap,
      physics: physics,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.46,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return const ProductCardShimmer(margin: EdgeInsets.zero);
      },
    );
  }
}
