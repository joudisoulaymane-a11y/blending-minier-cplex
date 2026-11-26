int nbstock=...;
int nbgrd=...;
int nbunits=...;
range stocks=1..nbstock;
range grd=1..nbgrd;
range units=1..nbunits;
dvar float+ x[stocks][grd][units];
dvar float+ need[grd];
dvar boolean y[units];
int ma[stocks]=...;
int cost[stocks]=...;
float P[stocks]=...;
float Mg[stocks]=...;
float S[stocks]=...;
int Demands[grd]=...;
float minP[grd]=...;
float maxMg[grd]=...;
float maxS[grd]=...;
int capacity[units]=...;
int blendcosts[grd][units]=...;
int CO2[units]=...;
float penalty[grd]=...;




//minimize sum(i in stocks,j in grd,k in units) x[i][j][k]*(cost[i]+blendcosts[j][k]);
//minimize sum(i in stocks,j in grd,k in units) x[i][j][k]*CO2[k];
minimize sum(i in stocks,j in grd,k in units) x[i][j][k]*(cost[i]+blendcosts[j][k])+sum(j in grd) penalty[j]*need[j];
subject to{
  forall(i in stocks) sum(j in grd,k in units) x[i][j][k]<=ma[i];
  //forall(j in grd) sum(i in stocks,k in units) x[i][j][k]==Demands[j];
  forall(j in grd) sum(i in stocks,k in units) x[i][j][k]+need[j]==Demands[j];
  forall(k in units) sum(i in stocks,j in grd) x[i][j][k]<=capacity[k];
  forall(j in grd) sum(i in stocks,k in units) (P[i]-minP[j])*x[i][j][k]>=0;
  forall(j in grd) sum(i in stocks,k in units) (Mg[i]-maxMg[j])*x[i][j][k]<=0;
  forall(j in grd) sum(i in stocks,k in units) (S[i]-maxS[j])*x[i][j][k]<=0;
}

execute {
    writeln("Valeur de l'objectif = ", cplex.getObjValue());
    for(var i in stocks){
        for(var k in units){
          writeln("la quantite utilisee du stock "+i+" pour le mélange HG utilisant l'unité BU"+k+" est :"+x[i][1][k]);
        }
    }
    for(var i in stocks){
        for(var k in units){
          writeln("la quantite utilisee du stock "+i+" pour le mélange LG utilisant l'unité BU"+k+" est :"+x[i][2][k]);
        }
    }
    writeln("il reste à satisfaire : "+need[1]+" de HG et "+need[2]+" de LG");
}
