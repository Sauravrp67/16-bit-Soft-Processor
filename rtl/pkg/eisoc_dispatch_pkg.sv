`default_nettype none
package eisoc_dispatch_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    typedef struct packed { logic int_iq,fp_iq,mem_iq,lq,sq,system_service,atomic_service,vector_service; } dispatch_demand_t;
    typedef struct packed {
        logic[count_width(INT_IQ_DEPTH)-1:0] int_iq;
        logic[count_width(FP_IQ_DEPTH)-1:0] fp_iq;
        logic[count_width(MEM_IQ_DEPTH)-1:0] mem_iq;
        logic[count_width(LQ_ENTRIES)-1:0] lq;
        logic[count_width(SQ_ENTRIES)-1:0] sq;
        logic system_service,atomic_service,vector_service;
    } dispatch_credits_t;
    typedef struct packed { work_ref_t work; renamed_instr_t instruction; dispatch_demand_t demand; } dispatch_admission_t;
    typedef dispatch_admission_t [RENAME_WIDTH-1:0] dispatch_admissions_t;
    typedef logic[count_width(DISPATCH_BUFFER_DEPTH)-1:0] staging_count_t;
    typedef decoded_instr_t [DISPATCH_BUFFER_DEPTH-1:0] staging_records_t;
    /* verilator lint_off UNUSEDSIGNAL */
    function automatic dispatch_demand_t demand(decoded_instr_t d);
        dispatch_demand_t r;r='0;
        if(executable(d)) begin
            if(d.vec_ctrl.valid || d.exec_class==EXEC_VEC)r.vector_service=1;
            else case(d.exec_class)
                EXEC_INT:r.int_iq=1;
                EXEC_FP:r.fp_iq=1;
                EXEC_MEM:begin
                    r.mem_iq=1;
                    if(d.mem_ctrl.atomic)r.atomic_service=1;
                    else begin r.lq=d.mem_ctrl.load;r.sq=d.mem_ctrl.store;end
                end
                EXEC_SYS:r.system_service=1;
                default:r.system_service=1; // unknown executable work cannot become a HINT
            endcase
        end
        return r;
    endfunction
    function automatic rob_obligations_t obligations(decoded_instr_t d);
        rob_obligations_t r;r='0;
        if(executable(d))begin
            r.execution=1;r.result=writer(d);
            r.resolution=branch(d);r.recovery=branch(d);
            r.memory=d.exec_class==EXEC_MEM || (d.vec_ctrl.valid && (d.mem_ctrl.load || d.mem_ctrl.store));
            // Legality/configuration dependencies cross execution-class boundaries (FP memory).
            // fflags/vxsat are effect dependencies, vxrm is an operand dependency;
            // ordered_csr belongs to ordered service, not a new legality predicate.
            r.validation=d.exec_class inside {EXEC_FP,EXEC_VEC,EXEC_SYS} || d.vec_ctrl.valid ||
                d.state_dependencies.fs || d.state_dependencies.vs || d.state_dependencies.frm ||
                d.state_dependencies.vtype || d.state_dependencies.vl || d.state_dependencies.vstart ||
                d.state_dependencies.vector_group || d.state_dependencies.csr_permissions || d.state_dependencies.privilege;
            r.effects=d.fp_ctrl.writes_fflags || d.exec_class inside {EXEC_SYS,EXEC_VEC};
            r.ordered=d.mem_ctrl.store || d.mem_ctrl.atomic || d.exec_class==EXEC_SYS;
            if(d.opcode==OP_FENCE_I)begin r='0;r.execution=1;r.ordered=1;end
        end
        return r;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
endpackage
`default_nettype wire
