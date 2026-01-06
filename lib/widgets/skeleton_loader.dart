import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SkeletonProductList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.all(10),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 10.0),
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 100, // Chiều cao giống FarmProductItem
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white),
                ),
                child: Row(
                  children: [
                    // Giả lập ảnh
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    SizedBox(width: 15),
                    // Giả lập text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50,
                            height: 10,
                            color: Colors.white,
                          ), // Tag
                          SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            height: 14,
                            color: Colors.white,
                          ), // Tên dài
                          SizedBox(height: 5),
                          Container(
                            width: 100,
                            height: 14,
                            color: Colors.white,
                          ), // Tên ngắn
                          SizedBox(height: 10),
                          Container(
                            width: 80,
                            height: 16,
                            color: Colors.white,
                          ), // Giá
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          childCount: 6, // Hiện sẵn 6 cái xương
        ),
      ),
    );
  }
}
