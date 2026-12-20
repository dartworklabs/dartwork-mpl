---
orphan: true
---

# Architecture decision records

This is a derived navigation index. Numbered records own their status and
relationships; this index does not establish current implementation or approval.
Proposed relationships have no effect and are excluded from approved successors.

| 번호·기록 | 제목 | 한 줄 결정 | 원문 상태 | 변경 대상·범위 | 승인된 후속 관계 |
| --- | --- | --- | --- | --- | --- |
| [ADR 0001](0001-oklab-centered-color-construction.md) | OKLab 중심 색 생성과 모델 기반 상대 Y 계약의 분리 | Generate in OKLab/OKLCH, preserve shipped outputs and isolate validation models. | Accepted | — | [ADR 0003](0003-allow-scoped-mcp-artifact-discovery.md) 부분 대체 |
| [ADR 0002](0002-separate-shipped-color-compatibility-from-oklab-authoring.md) | shipped 색 호환성과 OKLab authoring의 분리 | Reject the authoring-extension procedure; ADR 0001 remains authoritative. | **Rejected** (2026-08-02) | — | — |
| [ADR 0003](0003-allow-scoped-mcp-artifact-discovery.md) | Allow scoped MCP artifact discovery | Permit exactly two artifact tools/five templates with historical-core and full-live discovery checks. | Accepted — approved 2026-10-18; implementation pending | 부분 대체: ADR 0001 A1의 `mcp_discovery` live 전체 exact 일치 범위만 | — |
| [ADR 0004](0004-retained-input-revision-contract.md) | Retained input revision contract | Propose one delete tool and bounded opt-in revision/input retention, preserving artifact v1 and frozen baselines. | 제안 | 부분 대체: ADR 0001 A1의 `mcp_discovery` live 전체 exact 일치 범위와 ADR 0003의 닫힌 7개 추가 목록만 — 결정 1·2의 `delete_plot_inputs` 한 개 추가 및 그 투영 범위에 한정 | — |
| [ADR 0005](0005-capability-slices-and-test-colocation.md) | 기능 슬라이스, 테스트 동거, 경계 검사로 집행하는 구조 | Move code into capability slices with declared surfaces and colocated tests, enforced by a boundary checker; public interface and ADR 0001–0004 freezes unchanged. | Accepted (2026-10-22) | — | [ADR 0006](0006-scoped-input-preflight-contract.md) 부분 대체, [ADR 0008](0008-owner-priority-lock-reset.md) 부분 대체 |
| [ADR 0006](0006-scoped-input-preflight-contract.md) | Scoped input preflight contract | Record owner-approved B/C preflight exceptions; local implementation and task reviews complete. | Accepted (2026-10-29) | 부분 대체: ADR 0005 §1/§4 only: B nonfinite effective-margin ValueError; C invalid template return_format render_error reply | — |
| [ADR 0007](0007-python311-security-dependency-floor.md) | Python 3.11 minimum and security dependency floors | Apply the approved 0.6.0 Python 3.11+ support change and scoped security floors, retaining FastMCP 2.x/3.x. | Accepted — owner approved the support change on 2026-11-05. | No preceding freeze or lock changed | [ADR 0011](0011-python312-minimum.md) replaces the Python minimum |
| [ADR 0008](0008-owner-priority-lock-reset.md) | 소유자 결정 우선과 기존 잠금 재설정 | Keep aesthetic locks (colour values, fonts, preset look); release other interface, MCP and eval locks; owner decisions supersede earlier locks via separate ADRs. | Accepted (2026-11-15) | 부분 대체: ADR 0005 결정 1 중 미감 외 항목, ADR 0001 A1 `mcp_discovery`, ADR 0003 닫힌 목록 | — |
| [ADR 0009](0009-blueprint.md) | dartwork-mpl 청사진 결정 | Capability slices with functional core / imperative shell inside; aesthetic pixel and colour gates first; Handbook owns intent, invariants and gates. | Accepted (2026-11-15) | — | — |
| [ADR 0010](0010-release-gates.md) | 사용자에게 닿는 문은 소유자 한 명이 연다 | `main` merges, `v*` tags and PyPI uploads are opened only by team `release-owners` (the owner), enforced by rulesets and the `pypi` environment; approval is the owner's explicit instruction | Accepted | moves `develop`/`main` branch protection to rulesets | — |
| [ADR 0011](0011-python312-minimum.md) | Python 3.12 minimum | Require Python 3.12 or later and align CI and development tooling with the new minimum. | Accepted (2026-12-20) | Replaces the Python minimum in ADR 0007 | — |

ADR 0003의 원문 상태는 역사 기록 그대로다. 실제 구현 상태는 [artifact delivery 설계의 검증 기록](../superpowers/specs/2026-10-18-mcp-artifact-delivery-design.md)과 현재 코드를 확인한다. ADR 0004의 제안 관계는 미발효이며 승인된 후속 관계에 포함하지 않는다.

ADR 0006 records the owner's 2026-10-29 approval and partially replaces only ADR 0005 §1/§4 within its stated B/C scope. Local implementation and independent task reviews are complete; combined verification, final independent review and human PoC approval remain pending. Acceptance does not establish runtime verification or authorize public merge.

```{toctree}
:hidden:

0007-python311-security-dependency-floor
0011-python312-minimum
```
