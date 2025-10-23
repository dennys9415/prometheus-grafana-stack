# Contributing to Prometheus-Grafana Stack

We love your input! We want to make contributing to this project as easy and transparent as possible.

## Development Process

1. Fork the repo and create your branch from `main`.
2. If you've added code that should be tested, add tests.
3. If you've changed APIs, update the documentation.
4. Ensure the test suite passes.
5. Make sure your code lints.
6. Issue that pull request!

## Pull Request Guidelines

- **Code Style**: Use consistent formatting with the existing codebase
- **Documentation**: Update documentation for new features or changes
- **Testing**: Verify your changes work with the existing stack
- **Commit Messages**: Use clear, descriptive commit messages

## Setting Up Development Environment

1. **Fork and clone** the repository
```bash
git clone https://github.com/your-username/prometheus-grafana-stack.git
cd prometheus-grafana-stack
```

2. Create a branch for your feature

```bash
git checkout -b feature/amazing-feature
```

3. Test your changes

```bash
# Start the stack
docker-compose up -d

# Run validation
make validate

# Test functionality
./scripts/health-check.sh
```

4. Commit your changes

```bash
git add .
git commit -m "Add amazing feature"
git push origin feature/amazing-feature
```

## Areas for Contribution

### High Priority

* Additional alert rules for common services

* New Grafana dashboards

* Documentation improvements

* Performance optimizations

### Medium Priority

* Additional exporters integration

* Backup and restore enhancements

* Security improvements

* Monitoring templates

### Low Priority

* UI/UX improvements for documentation

* Translation/localization

* Community support

### Code Review Process

The core team reviews Pull Requests on a regular basis. After feedback has been given we expect responses within two weeks. After two weeks we may close the pull request if it isn't showing any activity.

### Bug Reports

We use GitHub issues to track public bugs. Report a bug by opening a new issue.

### Feature Requests

We welcome feature requests! Please open an issue and describe:

* The problem you're trying to solve

* Your proposed solution

* Any alternative solutions considered

### License

By contributing, you agree that your contributions will be licensed under the MIT License.

