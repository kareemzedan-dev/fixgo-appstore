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
    AssetsManager.slider5,
  ];

  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 172,
        autoPlay: true,
        enlargeCenterPage: true,
        aspectRatio: 16 / 9,
        autoPlayCurve: Curves.easeOutCubic,
        enableInfiniteScroll: true,

        autoPlayAnimationDuration: Duration(milliseconds: 800),
        viewportFraction: 0.88,
      ),
      items: images.map((url) {
        return Builder(
          builder: (BuildContext context) {
            return Container(
              width: MediaQuery.of(context).size.width,
              margin: EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: ColorsManager.primaryColor.withValues(alpha: 0.9),
                // boxShadow: [
                //   BoxShadow(
                //     color: Colors.grey[200]!,
                //     offset: Offset(5.0, 5.0),
                //     blurRadius: 10.0,
                //     spreadRadius: 2.0,
                //   ), //BoxShadow
                //   BoxShadow(
                //     color: Colors.white,
                //     offset: const Offset(0.0, 0.0),
                //     blurRadius: 0.0,
                //     spreadRadius: 0.0,
                //   ),
                // ],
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
