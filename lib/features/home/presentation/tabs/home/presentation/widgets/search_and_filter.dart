import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:go_router/go_router.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class SearchAndFilter extends StatefulWidget {
  final Function(String) onSearch;
  final VoidCallback onFilter;

  /// لو true → مجرد ضغط فقط بدون كتابة
  /// لو false → TextField عادي قابل للكتابة
  final bool openSearchPageOnly;

  final bool? showfiler;
  final bool onBrandBackground;

  /// Placeholder text; defaults to "Search for a service".
  final String? hintText;

  const SearchAndFilter({
    super.key,
    required this.onSearch,
    required this.onFilter,
    this.showfiler = true,
    this.openSearchPageOnly = true,
    this.onBrandBackground = false,
    this.hintText,
  });

  @override
  State<SearchAndFilter> createState() => _SearchAndFilterState();
}

class _SearchAndFilterState extends State<SearchAndFilter> {
  late final TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldColor = widget.onBrandBackground
        ? Colors.white
        : isDark
        ? const Color(0xFF1E1E1E)
        : Colors.white;
    final borderColor = widget.onBrandBackground
        ? Colors.white.withValues(alpha: 0.7)
        : isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xFFE8E8E8);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.w(16),
        vertical: AppSizes.h(10),
      ),
      child: Row(
        children: [
          /// Search Field
          Expanded(
            child: Container(
              height: AppSizes.h(54),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.r(16)),
              ),

              /// لو مجرد فتح صفحة فقط
              child: widget.openSearchPageOnly
                  ? InkWell(
                      onTap: () {
                        context.push("/search");
                      },
                      borderRadius: BorderRadius.circular(AppSizes.r(16)),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSizes.w(16),
                        ),
                        decoration: BoxDecoration(
                          color: fieldColor,
                          border: Border.all(color: borderColor),
                          borderRadius: BorderRadius.circular(AppSizes.r(16)),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              AssetsManager.search,
                              width: AppSizes.w(22),
                            ),

                            SizedBox(width: AppSizes.w(12)),

                            Text(
                              widget.hintText ??
                                  AppLocalizations.of(context).searchForService,
                              style: TextStyle(
                                fontSize: AppSizes.sp(14),
                                color: ColorsManager.darkGrey.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : TextField(
                      controller: searchController,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      textInputAction: TextInputAction.search,
                      cursorColor: ColorsManager.primaryColor,

                      onChanged: (value) {
                        if (!widget.openSearchPageOnly) {
                          widget.onSearch(value);
                        }
                      },

                      /// ✅ Submit
                      onSubmitted: (value) {
                        if (widget.openSearchPageOnly) {
                          context.push("/search", extra: value);
                        } else {
                          widget.onSearch(value);
                        }
                      },

                      decoration: InputDecoration(
                        fillColor: fieldColor,
                        hintText:
                            widget.hintText ??
                            AppLocalizations.of(context).searchForService,
                        hintStyle: TextStyle(
                          fontSize: AppSizes.sp(14),
                          color: ColorsManager.darkGrey,
                        ),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.r(16)),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.r(16)),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.r(16)),
                          borderSide: BorderSide(
                            color: ColorsManager.primaryColor.withValues(
                              alpha: 0.75,
                            ),
                            width: 1.4,
                          ),
                        ),
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(AppSizes.w(14)),
                          child: Image.asset(
                            AssetsManager.search,
                            width: AppSizes.w(22),
                          ),
                        ),
                      ),
                    ),
            ),
          ),

          // if (widget.showfiler == true) ...[
          //   SizedBox(width: AppSizes.w(10)),

          //   /// Filter Button
          //   GestureDetector(
          //     onTap: widget.onFilter,
          //     child: Container(
          //       width: AppSizes.w(46),
          //       height: AppSizes.h(54),
          //       decoration: BoxDecoration(
          //         color: widget.onBrandBackground
          //             ? ColorsManager.secondaryColor
          //             : ColorsManager.primaryColor,
          //         borderRadius: BorderRadius.circular(AppSizes.r(16)),
          //       ),
          //       child: Icon(
          //         Icons.tune_rounded,
          //         color: Colors.white,
          //         size: AppSizes.w(22),
          //       ),
          //     ),
          //   ),
          // ],
        ],
      ),
    );
  }
}
