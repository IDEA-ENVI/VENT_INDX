--{
create or replace procedure grid_aggreg_vix (in_id_component in number)
as
begin
-- Procedura pocita agregovane udaje pro velicinu ventilacni index
-- Vypocet probiha podle zadani ukolu c.1 za 4.q.2026
-- nov 2026-11-11
   declare
      w_start_time date;
      w_end_time date;

      w_id_component number(8,0);

      w_id_value_type_data number(8,0);
      
      w_id_aggreg_type_avg_1d number(8,0);
      w_id_aggreg_type_avg_1m number(8,0);
      w_id_aggreg_type_avg_1y number(8,0);

      w_id_aggreg_type_ome_d1 number(8,0);
      w_id_aggreg_type_ome_d2 number(8,0);
      w_id_aggreg_type_ome_d3 number(8,0);
      w_id_aggreg_type_ome_d4 number(8,0);

      w_id_aggreg_type_ome_m1 number(8,0);
      w_id_aggreg_type_ome_m2 number(8,0);
      w_id_aggreg_type_ome_m3 number(8,0);
      w_id_aggreg_type_ome_m4 number(8,0);

      w_id_aggreg_type_ome_y1 number(8,0);
      w_id_aggreg_type_ome_y2 number(8,0);
      w_id_aggreg_type_ome_y3 number(8,0);
      w_id_aggreg_type_ome_y4 number(8,0);

      w_min_values_1d number(6,0);
      w_min_values_1m number(6,0);
      w_min_values_1y number(6,0);

      w_value float;
      w_count number(8,0);

      w_count_1 number(8,0);
      w_count_2 number(8,0);
      w_count_3 number(8,0);
      w_count_4 number(8,0);

      w_running_time date;

      class_limit_1 number(5,0);
      class_limit_2 number(5,0);
      class_limit_3 number(5,0);
      begin

         w_id_component := in_id_component;
         w_min_values_1d := get_min_values(to_date('2020-01-01','yyyy-mm-dd'),'DD');

         select value_from into class_limit_1 from grid_c_class where class=1;
         select value_from into class_limit_2 from grid_c_class where class=2;
         select value_from into class_limit_3 from grid_c_class where class=3;

         select id into w_id_value_type_data     from grid_c_value_type      where fixed_id=1;

         select id into w_id_aggreg_type_avg_1d  from grid_c_aggreg_type where fixed_id=1;
         select id into w_id_aggreg_type_avg_1m  from grid_c_aggreg_type where fixed_id=2;
         select id into w_id_aggreg_type_avg_1y  from grid_c_aggreg_type where fixed_id=3;
         
         select id into w_id_aggreg_type_ome_d1  from grid_c_aggreg_type where fixed_id=4;
         select id into w_id_aggreg_type_ome_d2  from grid_c_aggreg_type where fixed_id=5;
         select id into w_id_aggreg_type_ome_d3  from grid_c_aggreg_type where fixed_id=6;
         select id into w_id_aggreg_type_ome_d4  from grid_c_aggreg_type where fixed_id=7;
         
         select id into w_id_aggreg_type_ome_m1  from grid_c_aggreg_type where fixed_id=8;
         select id into w_id_aggreg_type_ome_m2  from grid_c_aggreg_type where fixed_id=9;
         select id into w_id_aggreg_type_ome_m3  from grid_c_aggreg_type where fixed_id=10;
         select id into w_id_aggreg_type_ome_m4  from grid_c_aggreg_type where fixed_id=11;
         
         select id into w_id_aggreg_type_ome_y1  from grid_c_aggreg_type where fixed_id=12;
         select id into w_id_aggreg_type_ome_y2  from grid_c_aggreg_type where fixed_id=13;
         select id into w_id_aggreg_type_ome_y3  from grid_c_aggreg_type where fixed_id=14;
         select id into w_id_aggreg_type_ome_y4  from grid_c_aggreg_type where fixed_id=15;

         for rec_tab0 in (
            select distinct id_station,id_component,start_time,end_time
            from vix.grid_c_data_record
            where id_component = w_id_component
            order by id_station,id_component,start_time,end_time
            )
         loop
            delete from vix.grid_s_secondary_data
            where id_station=rec_tab0.id_station
            and id_component=rec_tab0.id_component
            and start_time>=rec_tab0.start_time
            and start_time< rec_tab0.end_time;
            commit;
         end loop;
         -- Cyklus pres vix.grid_c_data_record
         for rec_tab1 in (
            select distinct id_station,id_component,start_time,end_time
            from vix.grid_c_data_record
            where id_component = w_id_component
            order by id_station,id_component,start_time,end_time
            )
         loop
            w_running_time := rec_tab1.start_time;
            w_start_time := rec_tab1.start_time;
            w_end_time := rec_tab1.end_time;
            while (w_running_time < w_end_time) loop -- cyklus po hodine
               -- denni prumery
               select avg(value),count(value) into w_value,w_count
               from vix.grid_p_primary_data
               where id_station=rec_tab1.id_station
               and id_component=rec_tab1.id_component
               and start_time>=w_running_time
               and start_time< w_running_time + 1
               and id_value_type=w_id_value_type_data
               and value is not null;
               -- rozdeleni cetnosti podle OME - denni
               if w_count >= w_min_values_1d then
                  insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                  values (rec_tab1.id_station,rec_tab1.id_component,w_running_time,w_id_aggreg_type_avg_1d,w_value);
                  if rec_tab1.id_component=3 then -- rozdeleni do trid pocitame pouze pro ventilacni index
                     select count(value) into w_count_1
                     from vix.grid_p_primary_data
                     where id_station=rec_tab1.id_station
                     and id_component=rec_tab1.id_component
                     and start_time>=w_running_time
                     and start_time< w_running_time + 1
                     and id_value_type=w_id_value_type_data
                     and value > class_limit_1;

                     select count(value) into w_count_2
                     from vix.grid_p_primary_data
                     where id_station=rec_tab1.id_station
                     and id_component=rec_tab1.id_component                  
                     and start_time>=w_running_time
                     and start_time< w_running_time + 1
                     and id_value_type=w_id_value_type_data
                     and value > class_limit_2 and value <= class_limit_1;
                  
                     select count(value) into w_count_3
                     from vix.grid_p_primary_data
                     where id_station=rec_tab1.id_station
                     and id_component=rec_tab1.id_component                  
                     and start_time>=w_running_time
                     and start_time< w_running_time + 1
                     and id_value_type=w_id_value_type_data
                     and value > class_limit_3 and value <= class_limit_2;
                  
                     select count(value) into w_count_4
                     from vix.grid_p_primary_data
                     where id_station=rec_tab1.id_station
                     and id_component=rec_tab1.id_component                  
                     and start_time>=w_running_time
                     and start_time< w_running_time + 1
                     and id_value_type=w_id_value_type_data
                     and value <= class_limit_3;
                  
                     insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                     values (rec_tab1.id_station,rec_tab1.id_component,w_running_time,w_id_aggreg_type_ome_d1,100*w_count_1/w_count);

                     insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                     values (rec_tab1.id_station,rec_tab1.id_component,w_running_time,w_id_aggreg_type_ome_d2,100*w_count_2/w_count);
                  
                     insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                     values (rec_tab1.id_station,rec_tab1.id_component,w_running_time,w_id_aggreg_type_ome_d3,100*w_count_3/w_count);
                  
                     insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                     values (rec_tab1.id_station,rec_tab1.id_component,w_running_time,w_id_aggreg_type_ome_d4,100*w_count_4/w_count);
                  end if;
                  commit;
               end if;
               w_running_time := w_running_time + 1; -- pricteni jednoho dne
            end loop;
            for rec_tab2 in (
               select avg(value) as value,count(*) as count
               from vix.grid_p_primary_data
               where id_station=rec_tab1.id_station
               and id_component=rec_tab1.id_component
               and start_time>=rec_tab1.start_time
               and start_time< rec_tab1.end_time
               and id_value_type=w_id_value_type_data
               and value is not null
               )
            loop
               w_min_values_1m := get_min_values(rec_tab1.start_time,'MM');
               w_count := rec_tab2.count;
               -- mesicni prumery
               if w_count >= w_min_values_1m then
                  insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                  values (rec_tab1.id_station,rec_tab1.id_component,rec_tab1.start_time,w_id_aggreg_type_avg_1m,rec_tab2.value);
                  -- rozdeleni cetnosti podle OME - mesicni
                     select count(value) into w_count_1
                     from vix.grid_p_primary_data
                     where id_station=rec_tab1.id_station
                     and id_component=rec_tab1.id_component
                     and start_time>=w_start_time
                     and start_time< w_end_time
                     and id_value_type=w_id_value_type_data
                     and value > class_limit_1;

                     select count(value) into w_count_2
                     from vix.grid_p_primary_data
                     where id_station=rec_tab1.id_station
                     and id_component=rec_tab1.id_component                  
                     and start_time>=w_start_time
                     and start_time< w_end_time
                     and id_value_type=w_id_value_type_data
                     and value > class_limit_2 and value <= class_limit_1;

                     select count(value) into w_count_3
                     from vix.grid_p_primary_data
                     where id_station=rec_tab1.id_station
                     and id_component=rec_tab1.id_component                  
                     and start_time>=w_start_time
                     and start_time< w_end_time
                     and id_value_type=w_id_value_type_data
                     and value > class_limit_3 and value <= class_limit_2;

                     select count(value) into w_count_4
                     from vix.grid_p_primary_data
                     where id_station=rec_tab1.id_station
                     and id_component=rec_tab1.id_component                  
                     and start_time>=w_start_time
                     and start_time< w_end_time
                     and id_value_type=w_id_value_type_data
                     and value <= class_limit_3;

                     insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                     values (rec_tab1.id_station,rec_tab1.id_component,rec_tab1.start_time,w_id_aggreg_type_ome_m1,100*w_count_1/w_count);

                     insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                     values (rec_tab1.id_station,rec_tab1.id_component,rec_tab1.start_time,w_id_aggreg_type_ome_m2,100*w_count_2/w_count);

                     insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                     values (rec_tab1.id_station,rec_tab1.id_component,rec_tab1.start_time,w_id_aggreg_type_ome_m3,100*w_count_3/w_count);

                     insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                     values (rec_tab1.id_station,rec_tab1.id_component,rec_tab1.start_time,w_id_aggreg_type_ome_m4,100*w_count_4/w_count);               
               end if;
               commit;
            end loop;
         end loop;

         -- rocni prumery
         for rec_tab3 in (
            select distinct id_station,id_component,trunc(start_time,'year') as start_time,add_months(trunc(start_time,'year'),12) as end_time
            from vix.grid_c_data_record
            where id_component = w_id_component
            order by id_station
            )
         loop
            w_start_time := rec_tab3.start_time;
            w_end_time   := rec_tab3.end_time;
            w_min_values_1y := get_min_values(w_start_time,'YYYY');            
            select avg(value),count(*) into w_value,w_count
            from vix.grid_p_primary_data
            where id_station=rec_tab3.id_station
            and id_component=rec_tab3.id_component
            and start_time>=rec_tab3.start_time
            and start_time< rec_tab3.end_time
            and id_value_type=w_id_value_type_data
            and value is not null;

            delete from vix.grid_s_secondary_data where id_station = rec_tab3.id_station and id_component = rec_tab3.id_component and start_time = rec_tab3.start_time and id_aggreg_type = w_id_aggreg_type_avg_1y;
            delete from vix.grid_s_secondary_data where id_station = rec_tab3.id_station and id_component = rec_tab3.id_component and start_time = rec_tab3.start_time and id_aggreg_type = w_id_aggreg_type_ome_y1;
            delete from vix.grid_s_secondary_data where id_station = rec_tab3.id_station and id_component = rec_tab3.id_component and start_time = rec_tab3.start_time and id_aggreg_type = w_id_aggreg_type_ome_y2;
            delete from vix.grid_s_secondary_data where id_station = rec_tab3.id_station and id_component = rec_tab3.id_component and start_time = rec_tab3.start_time and id_aggreg_type = w_id_aggreg_type_ome_y3;
            delete from vix.grid_s_secondary_data where id_station = rec_tab3.id_station and id_component = rec_tab3.id_component and start_time = rec_tab3.start_time and id_aggreg_type = w_id_aggreg_type_ome_y4;

            if w_count >= w_min_values_1y then
               insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
               values (rec_tab3.id_station,rec_tab3.id_component,rec_tab3.start_time,w_id_aggreg_type_avg_1y,w_value);
               commit;
               -- rozdeleni cetnosti podle OME - rocni
                  select count(value) into w_count_1
                  from vix.grid_p_primary_data
                  where id_station=rec_tab3.id_station
                  and id_component=rec_tab3.id_component
                  and start_time>=w_start_time
                  and start_time< w_end_time
                  and id_value_type=w_id_value_type_data
                  and value > class_limit_1;

                  select count(value) into w_count_2
                  from vix.grid_p_primary_data
                  where id_station=rec_tab3.id_station
                  and id_component=rec_tab3.id_component               
                  and start_time>=w_start_time
                  and start_time< w_end_time
                  and id_value_type=w_id_value_type_data
                  and value > class_limit_2 and value <= class_limit_1;

                  select count(value) into w_count_3
                  from vix.grid_p_primary_data
                  where id_station=rec_tab3.id_station
                  and id_component=rec_tab3.id_component               
                  and start_time>=w_start_time
                  and start_time< w_end_time
                  and id_value_type=w_id_value_type_data
                  and value > class_limit_3 and value <= class_limit_2;

                  select count(value) into w_count_4
                  from vix.grid_p_primary_data
                  where id_station=rec_tab3.id_station
                  and id_component=rec_tab3.id_component               
                  and start_time>=w_start_time
                  and start_time< w_end_time
                  and id_value_type=w_id_value_type_data
                  and value <= class_limit_3;

                  insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                  values (rec_tab3.id_station,rec_tab3.id_component,rec_tab3.start_time,w_id_aggreg_type_ome_y1,100*w_count_1/w_count);

                  insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                  values (rec_tab3.id_station,rec_tab3.id_component,rec_tab3.start_time,w_id_aggreg_type_ome_y2,100*w_count_2/w_count);

                  insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                  values (rec_tab3.id_station,rec_tab3.id_component,rec_tab3.start_time,w_id_aggreg_type_ome_y3,100*w_count_3/w_count);

                  insert into vix.grid_s_secondary_data (id_station,id_component,start_time,id_aggreg_type,value)
                  values (rec_tab3.id_station,rec_tab3.id_component,rec_tab3.start_time,w_id_aggreg_type_ome_y4,100*w_count_4/w_count);
            end if;
            commit;
         end loop;
      end;
end grid_aggreg_vix;
/
--}
grant execute on grid_aggreg_vix to vix_rw_role;
create or replace public synonym grid_aggreg_vix for grid_aggreg_vix;
--select to_char(current_date,'yyyy-mm-dd hh24:mi:ss') from dual;
--execute grid_aggreg_vix(1);
--select to_char(current_date,'yyyy-mm-dd hh24:mi:ss') from dual;
exit;