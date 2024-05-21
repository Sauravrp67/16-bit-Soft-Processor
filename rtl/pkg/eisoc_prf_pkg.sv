`default_nettype none
package eisoc_prf_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_backend_pkg::*;
    localparam int SCALAR_READ_PORTS=INT_PRF_READ_PORTS+FP_PRF_READ_PORTS;
    typedef struct packed {logic valid;phys_ref_t physical;} prf_read_t;
    typedef prf_read_t[SCALAR_READ_PORTS-1:0] prf_reads_t;
    typedef logic[SCALAR_READ_PORTS-1:0][63:0] prf_values_t;
endpackage
`default_nettype wire
