name: Pull Request
description: Template for pull requests
body:
  - type: textarea
    id: summary
    attributes:
      label: Summary
      description: What does this PR do?
    validations:
      required: true
  - type: textarea
    id: testing
    attributes:
      label: Testing
      description: How was this tested?
    validations:
      required: true