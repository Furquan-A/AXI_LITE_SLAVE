class all_coverage_test extends axi_lite_base_test;
    `uvm_component_utils(all_coverage_test)

    function new(string name = "all_coverage_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        single_write_seq        seq1;
        wstrb_coverage_seq      seq2;
        address_coverage_seq    seq3;
        ordering_seq            seq4;
        back_to_back_sequence   seq5;
        read_all_seq            seq6;
        write_read_all_seq      seq7;
        repeated_write_seq      seq8;
        delayed_responses_seq   seq9;
        random_stress_seq       seq10;

        phase.raise_objection(this);

        seq1  = single_write_seq::type_id::create("seq1");
        seq2  = wstrb_coverage_seq::type_id::create("seq2");
        seq3  = address_coverage_seq::type_id::create("seq3");
        seq4  = ordering_seq::type_id::create("seq4");
        seq5  = back_to_back_sequence::type_id::create("seq5");
        seq6  = read_all_seq::type_id::create("seq6");
        seq7  = write_read_all_seq::type_id::create("seq7");
        seq8  = repeated_write_seq::type_id::create("seq8");
        seq9  = delayed_responses_seq::type_id::create("seq9");
        seq10 = random_stress_seq::type_id::create("seq10");

        seq1.start(envh.agnth.seqrh);
        seq2.start(envh.agnth.seqrh);
        seq3.start(envh.agnth.seqrh);
        seq4.start(envh.agnth.seqrh);
        seq5.start(envh.agnth.seqrh);
        seq6.start(envh.agnth.seqrh);
        seq7.start(envh.agnth.seqrh);
        seq8.start(envh.agnth.seqrh);
        seq9.start(envh.agnth.seqrh);
        seq10.start(envh.agnth.seqrh);

        phase.drop_objection(this);
    endtask
endclass