Tunnel = module("vrp","lib/Tunnel")
Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")
vRPSend = Tunnel.getInterface("Q_vestiario")
vRPReceiver = {}
Tunnel.bindInterface("Q_vestiario",vRPReceiver)