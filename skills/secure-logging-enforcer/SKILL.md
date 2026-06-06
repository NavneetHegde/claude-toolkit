---
name: Secure Logging Enforcer
description: Prevent logging of sensitive data in payment systems.
allowed-tools: []
---

## Rules
- No PAN in logs
- Mask sensitive data

## Detect
- string interpolation with card data
- logging request body

## Output
- Unsafe log
- Fixed version