`default_nettype none
package eisoc_frontend_integration_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_predictor_pkg::*;

    typedef struct packed {
        ftq_release_t reference;
        logic training_required;
        predictor_train_t training;
    } frontend_retire_t;

    typedef logic[count_width(COMMIT_WIDTH) - 1 : 0] retire_count_t;
    typedef frontend_retire_t[COMMIT_WIDTH - 1 : 0] retire_bundle_t;
    typedef logic[count_width(BACKEND_RELEASE_CAPACITY) - 1 : 0] backend_release_count_t;
    typedef ftq_release_t[BACKEND_RELEASE_CAPACITY - 1 : 0] backend_release_batch_t;

    typedef struct packed {
        fetch_stop_reason_e stop_reason;
        logic wait_valid;
        instr_id_t wait_instr;
        ftq_count_t free_ftq;
        logic correction_active;
        logic sync_active;
        logic transactions_drained;
        logic release_error;
        logic response_rejected;
    } frontend_status_t;
endpackage
`default_nettype wire
