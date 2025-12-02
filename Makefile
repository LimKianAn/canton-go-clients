CANTON_VERSION ?= v3.4.8
SPLICE_VERSION ?= v0.5.3
OAPI_CODEGEN := go tool oapi-codegen

# All splice API specs (14 total)
SPLICE_TARGETS := allocation_instruction_v1 allocation_v1 ans_external common_external common_internal \
	scan_proxy scan splitwell_internal sv_internal token_metadata_v1 transfer_instruction_v1 \
	validator_internal wallet_external wallet_internal

.PHONY: all clean ledger $(SPLICE_TARGETS)

all: ledger $(SPLICE_TARGETS)

# Canton ledger API
api/canton/openapi.yaml:
	@mkdir -p api/canton
	curl -sL "https://github.com/digital-asset/canton/releases/download/$(CANTON_VERSION)/canton-open-source-$(CANTON_VERSION:v%=%).tar.gz" | \
		tar -xzf - --strip-components=3 -C api/canton "canton-open-source-$(CANTON_VERSION:v%=%)/openapi/json-ledger-api"

# Splice API specs
api/splice/%.yaml:
	@mkdir -p api/splice
	curl -sL "https://github.com/digital-asset/decentralized-canton-sync/releases/download/$(SPLICE_VERSION)/$(SPLICE_VERSION:v%=%)_openapi.tar.gz" | \
		tar -xz -C api/splice

ledger: api/canton/openapi.yaml
	@mkdir -p .build
	go run ./cmd/overlay -spec $< -overlay api/canton/openapi-overlay.yaml > .build/ledger.yaml
	$(OAPI_CODEGEN) --config=pkg/ledger/config.yaml .build/ledger.yaml

# Splice clients
allocation_instruction_v1: api/splice/allocation-instruction-v1.yaml
	$(OAPI_CODEGEN) --config=pkg/allocation_instruction_v1/config.yaml $<

allocation_v1: api/splice/allocation-v1.yaml
	$(OAPI_CODEGEN) --config=pkg/allocation_v1/config.yaml $<

ans_external: api/splice/ans-external.yaml
	$(OAPI_CODEGEN) --config=pkg/ans_external/config.yaml $<

common_external: api/splice/common-external.yaml
	$(OAPI_CODEGEN) --config=pkg/common_external/config.yaml $<

common_internal: api/splice/common-internal.yaml
	$(OAPI_CODEGEN) --config=pkg/common_internal/config.yaml $<

scan_proxy: api/splice/scan-proxy.yaml
	$(OAPI_CODEGEN) --config=pkg/scan_proxy/config.yaml $<

scan: api/splice/scan.yaml
	$(OAPI_CODEGEN) --config=pkg/scan/config.yaml $<

splitwell_internal: api/splice/splitwell-internal.yaml
	$(OAPI_CODEGEN) --config=pkg/splitwell_internal/config.yaml $<

sv_internal: api/splice/sv-internal.yaml
	$(OAPI_CODEGEN) --config=pkg/sv_internal/config.yaml $<

token_metadata_v1: api/splice/token-metadata-v1.yaml
	$(OAPI_CODEGEN) --config=pkg/token_metadata_v1/config.yaml $<

transfer_instruction_v1: api/splice/transfer-instruction-v1.yaml
	$(OAPI_CODEGEN) --config=pkg/transfer_instruction_v1/config.yaml $<

validator_internal: api/splice/validator-internal.yaml
	$(OAPI_CODEGEN) --config=pkg/validator_internal/config.yaml $<

wallet_external: api/splice/wallet-external.yaml
	$(OAPI_CODEGEN) --config=pkg/wallet_external/config.yaml $<

wallet_internal: api/splice/wallet-internal.yaml
	$(OAPI_CODEGEN) --config=pkg/wallet_internal/config.yaml $<

clean:
	rm -rf .build api/canton/openapi.yaml api/canton/asyncapi.yaml api/splice pkg/*/client.gen.go
