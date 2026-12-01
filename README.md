# Tuluá Traffic Accidents

[**English**](README.md) | [Español](README.es.md)

> Open data, statistics and charts for traffic accidents in Tuluá.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![fl_chart](https://img.shields.io/badge/fl__chart-charts-FF6B6B)](https://pub.dev/packages/fl_chart)
[![Open Data](https://img.shields.io/badge/Open%20Data-Colombia-0EA5E9)](https://www.datos.gov.co/)

## Overview

A Flutter application with two modules: a statistics dashboard for traffic accidents in Tuluá and a CRUD for establishments. The accident dataset is processed with an Isolate to keep the UI responsive, while the CRUD consumes a REST API and supports image uploads.

## Features

- Processing of nearly 100,000 records with a Dart Isolate.
- Four accident statistics visualized with `fl_chart`.
- Consumption of Colombia's open data dataset.
- Establishments CRUD with logo upload.
- Integration with a REST parking API.
- Declarative navigation with `go_router`.
- Responsive layout for mobile and web.

## Tech Stack

- Flutter
- Dart
- Isolates
- fl_chart
- REST API
- go_router

## Getting Started

### Requirements

- Flutter 3.44 or newer
- Dart 3.11 or newer

### Installation and run

```bash
flutter pub get
flutter run
```

### Tests

```bash
flutter test
```

## Author

**José Alejandro Loaiza López**

- GitHub: [@jose-alejandro-loaiza-lopez](https://github.com/jose-alejandro-loaiza-lopez)
- University: Universidad Central del Valle del Cauca (UCEVA)

## License

This project is shared for academic and portfolio purposes. No license file is currently included.
