# Contributing to coolson

First, thank you for considering contributing! We appreciate all the help.

## How to Contribute

- **Report a bug**: Open an issue with details
- **Suggest a feature**: Open an issue to discuss
- **Submit a PR**: Follow the guidelines below

## Development Setup

1. Install Dart SDK 3.10+
2. Fork and clone the repository
3. Run `dart pub get`

## Code Quality

This project uses [coolint](https://pub.dev/packages/coolint) for linting.

```bash
dart analyze
```

Run before submitting PR.

## Tests

Run all tests with:

```bash
dart test
```

Generate coverage:

```bash
dart test --coverage=coverage
dart run coverage:format_coverage --lcov --in=coverage --out=coverage/lcov.info
```

## PR Checklist

- [ ] Passes `dart analyze`
- [ ] All tests pass
- [ ] New tests for new functionality
- [ ] Documentation updated

## License

By contributing, you agree that your code will be licensed under MIT.