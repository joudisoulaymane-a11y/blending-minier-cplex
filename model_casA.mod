
int nbstock=...;
range stocks=1..nbstock;
dvar float+ x[stocks];
dvar boolean y[stocks];
int ma[stocks]=...;
int cost[stocks]=...;
float P[stocks]=...;
float Mg[stocks]=...;

/*minimize sum(i in stocks) cost[i]*x[i];
subject to{
  sum(i in stocks) x[i]==1000;
  forall(i in stocks) x[i]<=ma[i];
  sum(i in stocks) P[i]*x[i] >= 280;
  sum(i in stocks) Mg[i]*x[i] <= 15;
}*/

minimize sum(i in stocks) cost[i]*x[i];
subject to{
  sum(i in stocks) x[i]==1000;
  forall(i in stocks) x[i]<=ma[i];
  sum(i in stocks) P[i]*x[i] >= 280;
  sum(i in stocks) Mg[i]*x[i] <= 15;
  forall(i in stocks) x[i]>=300*y[i];
  forall(i in stocks) x[i]<=1000*y[i];
}

execute {
    writeln("Solution optimale :", x);
    writeln("Solution optimale :", y);
    writeln("Valeur de l'objectif = ", cplex.getObjValue());
}