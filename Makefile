.DEFAULT_GOAL := help

# Each profile gets its own generated package and build directory.
PROFILE ?= small
PYTHON ?= python3
JOBS ?= 2
TRACE ?= 0
TRACE_FLAG = $(if $(filter 1,$(TRACE)),--trace,)

.PHONY: help config lint test-common regression-common clean

help:
	@echo 'EISoC common RTL infrastructure (Small, Base and Large compile separately)'
	@echo '  make config PROFILE=small|base|large'
	@echo '  make lint PROFILE=small|base|large'
	@echo '  make test-common PROFILE=small|base|large [JOBS=2] [TRACE=1]'
	@echo '  make regression-common [JOBS=2] [TRACE=1]'
	@echo '  make test-decode PROFILE=small|base|large [JOBS=2] [TRACE=1]'
	@echo '  make regression-decode [JOBS=2] [TRACE=1]'
	@echo '  make test-predictor PROFILE=small|base|large [JOBS=2] [TRACE=1]'
	@echo '  make regression-predictor [JOBS=2] [TRACE=1]'
	@echo '  make test-fetch PROFILE=small|base|large [JOBS=2] [TRACE=1]'
	@echo '  make regression-fetch [JOBS=2] [TRACE=1]'
	@echo '  make test-frontend PROFILE=small|base|large [JOBS=2] [TRACE=1]'
	@echo '  make regression-frontend [JOBS=2] [TRACE=1]'
	@echo '  make benchmark-frontend PROFILE=small|base|large [JOBS=2]'
	@echo '  make test-rename PROFILE=small|base|large [TRACE=1]'
	@echo '  make regression-rename [JOBS=2]'
	@echo '  make regression-all [JOBS=2]'
	@echo '  make clean  (remove generated build products and logs)'

config:
	$(PYTHON) scripts/generate_config.py --profile $(PROFILE)

lint:
	$(PYTHON) scripts/run_regression.py --mode lint --profile $(PROFILE)

test-common:
	$(PYTHON) scripts/run_regression.py --profile $(PROFILE) --jobs $(JOBS) $(TRACE_FLAG)

regression-common:
	$(PYTHON) scripts/run_regression.py --all --jobs $(JOBS) $(TRACE_FLAG)

clean:
	$(PYTHON) -c 'import shutil; from pathlib import Path; p=Path("build"); shutil.rmtree(p) if p.exists() else None'

.PHONY: test-decode regression-decode

test-decode:
	$(PYTHON) scripts/run_decode_regression.py --profile $(PROFILE) --jobs $(JOBS) $(TRACE_FLAG)

regression-decode:
	$(PYTHON) scripts/run_decode_regression.py --all --jobs $(JOBS) $(TRACE_FLAG)

.PHONY: test-predictor regression-predictor

test-predictor:
	$(PYTHON) scripts/run_predictor_regression.py --profile $(PROFILE) --jobs $(JOBS) $(TRACE_FLAG)

regression-predictor:
	$(PYTHON) scripts/run_predictor_regression.py --all --jobs $(JOBS) $(TRACE_FLAG)

.PHONY: test-fetch regression-fetch

test-fetch:
	$(PYTHON) scripts/run_fetch_regression.py --profile $(PROFILE) --jobs $(JOBS) $(TRACE_FLAG)

regression-fetch:
	$(PYTHON) scripts/run_fetch_regression.py --all --jobs $(JOBS) $(TRACE_FLAG)

.PHONY: test-frontend regression-frontend benchmark-frontend regression-all

test-frontend:
	$(PYTHON) scripts/run_frontend_regression.py --profile $(PROFILE) --jobs $(JOBS) $(TRACE_FLAG)

regression-frontend:
	$(PYTHON) scripts/run_frontend_regression.py --all --jobs $(JOBS) $(TRACE_FLAG)

benchmark-frontend:
	$(PYTHON) scripts/run_frontend_regression.py --benchmark --profile $(PROFILE) --jobs $(JOBS) $(TRACE_FLAG)

regression-all:
	$(MAKE) regression-common
	$(MAKE) regression-decode
	$(MAKE) regression-predictor
	$(MAKE) regression-fetch
	$(MAKE) regression-frontend
	$(MAKE) regression-rename
	$(MAKE) regression-rob
	$(MAKE) regression-backend-allocation

.PHONY: test-rename regression-rename negative-rename

test-rename:
	$(PYTHON) scripts/run_rename_regression.py --profile $(PROFILE) --jobs $(JOBS) $(TRACE_FLAG)

regression-rename:
	$(PYTHON) scripts/run_rename_regression.py --all --jobs $(JOBS) $(TRACE_FLAG)

negative-rename:
	$(PYTHON) scripts/run_rename_negative_controls.py --jobs $(JOBS)

.PHONY: test-rob regression-rob regression-backend-allocation negative-rob

test-rob:
	$(PYTHON) scripts/run_rob_regression.py --profile $(PROFILE) --jobs $(JOBS) $(TRACE_FLAG)

regression-rob:
	$(PYTHON) scripts/run_rob_regression.py --all --scope unit --jobs $(JOBS) $(TRACE_FLAG)

regression-backend-allocation:
	$(PYTHON) scripts/run_rob_regression.py --all --scope integration --jobs $(JOBS) $(TRACE_FLAG)

negative-rob:
	$(PYTHON) scripts/run_rob_negative_controls.py --jobs $(JOBS)
