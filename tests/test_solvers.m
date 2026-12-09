function test_solvers()
  convergence = solver_convergence();
  assert(abs(convergence.orders-[1,2,4])<[0.2,0.2,0.3]);
  assert(all(diff(convergence.adaptive(:,2))<0));
  [time,states,stats] = integrate(@(t,x) t,[0,1],0,struct('dt',0.3,'solver','rk4'));
  assert(time,[0;0.3;0.6;0.9;1],1e-14);
  assert(states,time.^2/2,1e-14);
  assert(stats.calls==16 && stats.accepted==4 && stats.rejected==0);
  [time,states,stats] = integrate(@(t,x) -x,[0,1],1,struct('dt',1,'solver','rk45','rtol',1e-10));
  assert(time(end),1);
  assert(states(end),exp(-1),1e-8);
  assert(stats.rejected>0 && stats.calls==7*(stats.accepted+stats.rejected));
  styles = {'backward_euler','implicit_midpoint','adams_bashforth'};
  tolerances = [0.02,0.0002,0.001];
  for index = 1:numel(styles)
    [time,states,stats] = integrate(@(t,x) -x,[0,1],1,struct('dt',0.037,'solver',styles{index}));
    assert(strcmp(stats.status,'success') && time(end)==1);
    assert(states(end),exp(-1),tolerances(index));
  end
  [~,states,stats] = integrate(@(t,x) [x(2);-x(1)],[0,50],[1;0], ...
                                struct('dt',0.05,'solver','verlet','acceleration',@(t,q) -q));
  assert(strcmp(stats.status,'success'));
  assert(max(abs(sum(states.^2,2)-1))<0.001);
  [~,~,stats] = integrate(@(t,x) NaN,[0,1],1,struct());
  assert(strcmp(stats.status,'diverged') && stats.accepted==0);
  [~,~,stats] = integrate(@(t,x) x,[0,1],1,struct('max_steps',2));
  assert(strcmp(stats.status,'max_steps') && stats.accepted==2);
  [~,~,stats] = integrate(@(t,x) x,[1e16,1e16+10],1,struct('dt',0.01));
  assert(strcmp(stats.status,'step_underflow'));
  [~,~,stats] = integrate(@(t,x) x+1,[0,1],1,struct('dt',1,'solver','backward_euler'));
  assert(strcmp(stats.status,'nonconverged'));
  [~,~,stats] = integrate(@(t,x) 1,[0,1],-0.4,struct('dt',0.3,'event',@(t,x) x,'event_direction',1));
  assert(stats.events.time,0.4,1e-14);
  fail('integrate(@(t,x) x,[0,1],1,struct("dt",0))','positive');
  fail('integrate(@(t,x) 1,[0,1],[1;1],struct())','state column');
  fail('simulate("double_pendulum",struct("solver","verlet"))','separable');
  coarse = pendulum_energy(struct('tspan',[0,4],'dt',0.04,'rtol',1e-11,'atol',1e-13));
  assert(all(coarse.maximum(2,:)<coarse.maximum(1,:)));
end
