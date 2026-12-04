import 'dart:io';

/// Memeriksa apakah [error] merupakan [SocketException] pada platform native.
bool isNetworkSocketError(Object error) => error is SocketException;
