  se (nParamNumPed = 0){
    nParamCodEmp = E120PED_CodEmp;
    nParamCodFil = E120PED_CodFil;
    nParamNumPed = E120PED_NumPed;
  } senao {
    E120PED_CodEmp = nParamCodEmp;
    E120PED_CodFil = nParamCodFil;
    E120PED_NumPed = nParamNumPed;
  }