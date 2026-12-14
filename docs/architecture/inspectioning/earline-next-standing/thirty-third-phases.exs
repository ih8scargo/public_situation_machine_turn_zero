Code.require_file("scripts/thirtieth-at-rest.exs")
alias PublicSituationMachineTurnZero.{Grounding, Architecture.AtRestConjoint}
alias PublicSituationMachineTurnZeroWeb.AtRestLive
path=System.fetch_env!("EARLINE_PHASE_PATH")
targets=[{AtRestLive,:refresh_context,1}, {AtRestLive,:current_packet?,2},
  {AtRestLive,:conjoint_packet,5},{AtRestLive,:conjoint_groundward,1},{AtRestConjoint,:read,6},{Grounding,:read,1}]

for {m,_,_}=mfa<-targets do
  Code.ensure_loaded!(m)
  1 = :erlang.trace_pattern(mfa,true,[:local,:call_time])
end
snapshot=fn ->
 for {m,f,a}=mfa<-targets, into: %{} do
   t=case :erlang.trace_info(mfa,:call_time) do
     {:call_time,null} when null in [false, :undefined] -> {0,0}
     {:call_time,rows} ->
       case Enum.find(rows,fn {who,_,_,_}->who==self() end) do
         nil -> {0,0}
         {_,n,s,us} -> {n,s*1_000_000+us}
       end
   end
   {"#{m}.#{f}/#{a}",Tuple.to_list(t)}
 end
end
events=[[:phoenix,:live_view,:handle_event,:start],[:phoenix,:live_view,:handle_event,:stop],
 [:public_situation_machine_turn_zero,:repo,:query]]
:ok=:telemetry.attach_many("earline-held-local-observer",events,fn
  [:phoenix,:live_view,:handle_event,:start],_,meta,_ ->
    if meta.event in ["at-rest-conjoint","at-rest-encompassing-read"] do
      :erlang.trace(self(),true,[:call])
      Process.put(:earline_event,{meta.event,meta.params["action"],snapshot.(),0,0})
    end
  [:public_situation_machine_turn_zero,:repo,:query],measure,_,_ ->
    case Process.get(:earline_event) do
      {event,action,before,n,us}->Process.put(:earline_event,{event,action,before,n+1,
        us+System.convert_time_unit(measure.query_time || 0,:native,:microsecond)})
      nil->:ok
    end
  [:phoenix,:live_view,:handle_event,:stop],measure,_,_ ->
    case Process.delete(:earline_event) do
      {event,action,before,n,us}->
        delta=Map.new(snapshot.(),fn {key,[c,t]}->[bc,bt]=before[key]; {key,[c-bc,t-bt]} end)
        File.write!(path,Jason.encode!(%{event: event,action: action, sql_queries: n, sql_query_microseconds: us,
          handler_microseconds: System.convert_time_unit(measure.duration,:native,:microsecond), phases: delta})<>"\n",[:append])
      nil->:ok
    end
end,nil)
