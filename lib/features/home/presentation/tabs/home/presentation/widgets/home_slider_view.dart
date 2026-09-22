import 'package:carousel_slider/carousel_slider.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/core/utils/colors_manager.dart';
import 'package:flutter/material.dart';

class HomeSliderView extends StatelessWidget {
  HomeSliderView({super.key});

  final images = [
    AssetsManager.slider1,
    AssetsManager.slider2,
    AssetsManager.slider3,
    AssetsManager.slider4,
  ];

  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 180,
        autoPlay: true,
        enlargeCenterPage: true,
        aspectRatio: 16 / 9,
        autoPlayCurve: Curves.easeInBack,
        enableInfiniteScroll: true,

        autoPlayAnimationDuration: Duration(milliseconds: 800),
        viewportFraction: 0.7,
      ),
      items: images.map((url) {
        return Builder(
          builder: (BuildContext context) {
            return Container(
              width: MediaQuery.of(context).size.width,
              margin: EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: ColorsManager.primaryColor.withValues(alpha: 0.9),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 16,
                    // spreadRadius: 2,
                    offset: Offset(0.1, 0.8),
                    color: ColorsManager.darkGrey,
                  ),
                ],
                image: DecorationImage(
                  image: AssetImage(url),
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
