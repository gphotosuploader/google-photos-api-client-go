name: Bug report
description: Something isn't working as expected
labels: ["bug"]
body:

- type: markdown
    attributes:
      value: |
        Thanks for taking the time to report a bug. Please check the  [existing issues](https://github.com/gphotosuploader/google-photos-api-client-go/issues) first.

- type: textarea
    id: description
    attributes:
      label: What happened?
      description: A clear description of the bug, and what you expected to happen instead.
    validations:
      required: true

- type: textarea
    id: context
    attributes:
      label: Additional context
      description: E.g. running gphotos-uploader-cli, used by another project.

- type: checkboxes
    id: secrets
    attributes:
      label: Before submitting
      options:
        - label: I have removed secrets (e.g. `ClientSecret`, tokens) from everything pasted above.
          required: true
