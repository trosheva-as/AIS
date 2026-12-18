#!/bin/bash
# скрипт для сбора данных при помощи  bpftrace

PROM_DIR="/var/lib/node_exporter/textfile_collector"		#переменная с указанием пути куда пойдут результаты

#процессы
sudo bpftrace -e 'tracepoint:syscalls:sys_enter_execve { @c = count(); } interval:s:10 { print(@c); exit(); }' 2>/dev/null | tail -1 | awk -F': ' '{print $2}'| while  read v; do
	[ -n "$v" ] && echo  "ebpf_processes_started_total $v" > "$PROM_DIR/procs.prom"
done

#потоки
sudo bpftrace -e 'uprobe:libc:pthread_create { @c = count(); } interval:s:10 { print(@c); exit(); }' 2>/dev/null | tail -1 | awk -F': ' '{print $2}'| while  read v; do
        [ -n "$v" ] && echo  "ebpf_threads_created_total $v" > "$PROM_DIR/threads.prom"
done

#планировщик
sudo bpftrace -e 'tracepoint:sched:sched_switch { @c = count(); } interval:s:10 { print(@c); exit(); }' 2>/dev/null | tail -1 | awk -F': ' '{print $2}'| while  read v; do
        [ -n "$v" ] && echo  "ebpf_schelduler_switches_total $v" > "$PROM_DIR/sched.prom"
done

#прерывания
sudo bpftrace -e 'tracepoint:irq:irq_handler_entry { @c = count(); } interval:s:10 { print(@c); exit(); }' 2>/dev/null | tail -1 | awk -F': ' '{print $2}'| while  read v; do
        [ -n "$v" ] && echo  "ebpf_interrupts_total $v" > "$PROM_DIR/irqs.prom"
done

#объем принятых и переданных сетевых данных
sudo bpftrace -e 'kprobe:tcp_sendmsg { @tx = sum(arg2); } kprobe:tcp_recvmsg { @rx = sum(arg2); } interval:s:10 {print(@tx); print(@rx); exit(); }' 2>/dev/null | tail -2 | while read line; do
        value=$(echo "$line" | awk -F': ' '{print $2}')
	if echo "$line" |  grep -q '@tx'; then
		 echo  "ebpf_network_transmit_bytes_total $value" > "$PROM_DIR/net_tx.prom"
	else
		echo  "ebpf_network_receive_bytes_total $value" > "$PROM_DIR/net_rx.prom"
	fi
done

#объем операций ввода/вывода файловой системы
sudo bpftrace -e 'tracepoint:block:block_rq_issue /args->rwbs == "R"/ { @r = sum(args->bytes); } tracepoint:block:block_rq_issue /args->rwbs == "W"/ { @w = sum(args->bytes); } interval:s:10 {print(@r); print(@w); exit(); }' 2>/dev/null | grep -E '@r:|@w:' | while read line; do
        value=$(echo "$line" | awk -F': ' '{print $2}')
        if echo "$line" |  grep -q '@r'; then
        	echo  "ebpf_disk_read_bytes_total $value" > "$PROM_DIR/disk_read.prom"
	else
        	echo  "ebpf_disk_written_bytes_total $value" > "$PROM_DIR/disk_write.prom"
	fi
done

