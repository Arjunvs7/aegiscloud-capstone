# AegisCloud - Container Security Scanning Using Trivy

## 1. Objective

Integrate Trivy vulnerability scanning into the AegisCloud DevSecOps CI/CD pipeline to identify vulnerable operating-system packages in Docker images before deployment.

The implementation includes:
- Container image vulnerability scanning.
- Vulnerable package identification.
- Security remediation through package updates.
- Automated scanning using GitHub Actions.
- HIGH and CRITICAL vulnerability security gate.
- JSON vulnerability report generation and artifact storage.

## 2. Tools and Technologies

| Tool | Purpose |
|---|---|
| AWS EC2 | Hosts the AegisCloud Bastion |
| Ubuntu 24.04 LTS | Bastion operating system |
| Trivy 0.77.0 | Vulnerability scanner on Bastion |
| Alpine Linux | Container base image |
| Docker | Container image build in GitHub Actions |
| GitHub | Source code repository |
| GitHub Actions | CI/CD automation |
| Python 3 | JSON vulnerability report analysis |

## 3. Trivy Installation and OS Scanning

Trivy was installed on the AegisCloud Bastion server.

Version verification:

```bash
trivy --version
```

The Bastion operating system was scanned using:

```bash
sudo trivy rootfs --scanners vuln --pkg-types os /
```

The initial scan identified vulnerabilities in installed Ubuntu operating-system packages.

The JSON report was generated at:

`/tmp/aegiscloud-trivy.json`

The scan reported Critical, High, Medium and Low findings. Some findings did not have a fixed version available. Ubuntu security backports can affect how package versions should be interpreted.

## 4. Container Image Scanning

Alpine Linux images were scanned using Trivy.

Initial scan:

```bash
sudo trivy image --scanners vuln --pkg-types os alpine:3.24
```

The scan identified 43 vulnerabilities:

| Severity | Findings |
|---|---:|
| Critical | 0 |
| High | 13 |
| Medium | 17 |
| Low | 13 |
| Total | 43 |

The initial scan also identified an older Alpine 3.21 image as unsupported.

## 5. Vulnerability Remediation

The fixable package findings in Alpine 3.24 included:

| Package | Detected Version | Fixed Version |
|---|---|---|
| busybox | 1.37.0-r31 | 1.37.0-r35 |
| libcrypto3 | 3.5.9-r0 | 3.5.10-r0 |
| libssl3 | 3.5.9-r0 | 3.5.10-r0 |
| zlib | 1.3.2-r1 | 1.4-r0 |

The Dockerfile was updated to use Alpine 3.24 and apply available package updates.

File: `app/Dockerfile`

```dockerfile
FROM alpine:3.24

RUN apk update && \
    apk upgrade --no-cache && \
    apk add --no-cache ca-certificates

CMD ["sh"]
```

## 6. GitHub Actions Integration

A GitHub Actions workflow was created:

`.github/workflows/trivy-scan.yml`

The workflow performs the following operations:

1. Checks out the repository.
2. Builds the Docker image.
3. Scans the image using Trivy.
4. Blocks the workflow when fixable HIGH or CRITICAL vulnerabilities are detected.
5. Generates a JSON vulnerability report.
6. Uploads the report as a GitHub Actions artifact.

The security gate uses:

```yaml
severity: HIGH,CRITICAL
ignore-unfixed: true
exit-code: '1'
```

The scanner uses OS package vulnerability detection.

## 7. Successful Security Scan

The updated Docker image was scanned through GitHub Actions.

The successful workflow reported:

| Metric | Result |
|---|---:|
| OS packages scanned | 17 |
| Vulnerabilities detected | 0 |
| HIGH findings | 0 |
| CRITICAL findings | 0 |

The workflow completed successfully, and the JSON report was uploaded as an artifact.

## 8. Negative Security Gate Test

A separate workflow was created:

`.github/workflows/trivy-gate-test.yml`

This workflow intentionally scans a vulnerable Alpine image:

```yaml
image-ref: alpine:3.24
severity: HIGH,CRITICAL
ignore-unfixed: true
exit-code: '1'
```

The negative test detected:

| Severity | Findings |
|---|---:|
| HIGH | 13 |
| CRITICAL | 0 |

Trivy returned exit code 1, and GitHub Actions marked the job as failed.

This was an intentional failure used to verify that the security gate blocks an image when qualifying vulnerabilities are detected.

## 9. Final Results

- Installed and configured Trivy on the Bastion.
- Performed operating-system vulnerability scanning.
- Scanned Alpine container images.
- Identified vulnerable packages and available fixes.
- Updated the Dockerfile to apply package upgrades.
- Integrated Trivy into GitHub Actions.
- Generated and uploaded a JSON security report.
- Verified a successful scan for the updated image.
- Verified that the security gate blocks a vulnerable image.

## 10. Security Considerations

The successful container scan covers operating-system package vulnerabilities. It does not prove that the complete application is free from vulnerabilities.

Further security testing should include application dependencies, source-code analysis, configuration review and runtime security checks.

The vulnerability results should also be reviewed periodically because new vulnerabilities may be published after an image has been scanned.

## 11. Conclusion

Trivy was successfully integrated into the AegisCloud DevSecOps pipeline. Automated vulnerability scanning and a HIGH/CRITICAL security gate help prevent vulnerable container images from progressing through the CI/CD workflow.
---

## 12. Project Evidence and Screenshots

### 12.1 Initial Container Vulnerability Scan

The initial Trivy scan of Alpine 3.24.4 detected 43 vulnerabilities.

![Initial Trivy scan](screenshots/01-trivy-initial-scan.webp)

### 12.2 Updated Container Image Scan

Evidence of the updated container image vulnerability scan.

![Updated image scan](screenshots/02-trivy-updated-image-clean.webp)

### 12.3 Successful GitHub Actions Workflow

The GitHub Actions security scanning workflow completed successfully.

![Successful GitHub Actions workflow](screenshots/03-github-actions-success.webp)

### 12.4 Trivy JSON Report Artifact

The JSON vulnerability report was generated and uploaded as a GitHub Actions artifact.

![Trivy JSON report artifact](screenshots/04-trivy-json-artifact.webp)

### 12.5 Negative Security Gate Test

The intentionally vulnerable Alpine image triggered the security gate because HIGH vulnerabilities were detected.

![Negative security gate test](screenshots/05-trivy-negative-security-test.webp)
