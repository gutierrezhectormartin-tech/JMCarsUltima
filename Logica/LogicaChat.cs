using Logica.Interfaces;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Persistencia;
using Modelo;
using Persistencia.Interfaces;

namespace Logica
{
    public class LogicaChat : ILogicaChat
    {
        private readonly IPersistenciaChat _persistenciaChat;
        private readonly IPersistenciaRegistroActividad _persistenciaRegistroActividad;
        private readonly ILogicaVehiculo _logicaVehiculo;
        public LogicaChat()
        {
            _persistenciaChat = FabricaPersistencia.GetInstancia().GetPersistenciaChat();
            _persistenciaRegistroActividad = FabricaPersistencia.GetInstancia().GetPersistenciaRegistroActividad();
            _logicaVehiculo = FabricaLogica.GetInstancia().GetLogicaVehiculo();
        }

        public List<Chat> ListarChatsPorUsuario(int pIdUsuario)
        {
            return _persistenciaChat.ListarChatsPorUsuario(pIdUsuario);
        }

        public List<Mensaje> ObtenerMensajes(int pIdChat, int pIdUsuario)
        {
            return _persistenciaChat.ObtenerMensajes(pIdChat, pIdUsuario);
        }

        public int ObtenerOCrearChat(int pIdVehiculo, int pIdComprador)
        {
            Vehiculo vehiculo = _logicaVehiculo.DetalleVehiculo(pIdVehiculo);

            if(vehiculo == null)
            {
                throw new Exception("El vehiculo no existe");
            }
            int idVendedor = vehiculo.Vendedor.IdUsuario;

            if(pIdComprador == idVendedor)
            {
                throw new Exception("No se puede crear una conversacion con usted mismo");
            }

            return _persistenciaChat.ObtenerOCrearChat(pIdVehiculo, pIdComprador, idVendedor);
        }

        public void EnviarMensaje(int pIdChat, int pIdEmisor, string pContenido)
        {
            if(string.IsNullOrWhiteSpace(pContenido))
            {
                throw new Exception("El mensaje no puede estar vacio");
            }

            _persistenciaChat.EnviarMensaje(pIdChat, pIdEmisor, pContenido);
            try
            {
                _persistenciaRegistroActividad.RegistrarActividad(pIdEmisor, "Envia Mensaje", $"Mensaje enviado al chat id {pIdChat}");
            }
            catch (Exception)
            {
            }
        }
        public List<Chat> ListarChatsPorVehiculo(int pIdVehiculo, int pIdUsuario)
        {
            Vehiculo vehiculo = _logicaVehiculo.DetalleVehiculo(pIdVehiculo);

            if(vehiculo == null)
            {
                throw new Exception("El vehiculo no existe");
            }
            if(vehiculo.Vendedor.IdUsuario != pIdUsuario)
            {
                throw new Exception("No tiene permiso para ver las consultas de este vehiculo");
            }

            return _persistenciaChat.ListarChatsPorVehiculo(pIdVehiculo);
        }
    }
}
