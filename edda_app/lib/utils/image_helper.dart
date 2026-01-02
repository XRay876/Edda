import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

const kNoImage =
    'https://dummyimage.com/600x400/cccccc/ffffff&text=no+image';

Widget safeNetworkImage(String url,
    {double? height, double? width, BoxFit fit = BoxFit.cover}) {
  final _url = url.trim().isEmpty ? kNoImage : url;
  return CachedNetworkImage(
    imageUrl   : _url,
    height     : height,
    width      : width,
    fit        : fit,
    errorWidget: (_, __, ___) => Container(
      height: height,
      width : width,
      color : Colors.grey[300],
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported_outlined, size: 48),
    ),
  );
}
