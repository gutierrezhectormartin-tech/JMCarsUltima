using System;
using System.Collections.Generic;
using System.Text;
using JMCarsApp.DTOs;

namespace JMCarsApp.Services
{
    public class SessionService
    {
        public UsuarioDTO? Usuario { get; private set; }
        public string? Token { get; private set; }

        public bool EstadoLogueado => Usuario != null;
        public bool EsAdmin => Usuario?.RolUsu == 1;
        public bool EsEscribano => Usuario?.RolUsu == 2;
        public bool EsCliente => Usuario?.RolUsu == 3;

        public event Action? CambioSesion;
        private readonly EstadoPantallasService _estadoPantallas;

        public SessionService(EstadoPantallasService pEstadoPantallas)
        {
            _estadoPantallas = pEstadoPantallas;
        }
        public void Iniciar(UsuarioDTO pUsuario, string pToken)
        {
            Usuario = pUsuario;
            Token = pToken;
            CambioSesion?.Invoke();
        }

        public void ActualizarNombre(string pNombre)
        {
            if (Usuario == null)
            {
                return;
            }
            Usuario.NombreCompleto = pNombre;
            CambioSesion?.Invoke();
        }

        public void Cerrar()
        {
            Usuario = null;
            Token = null;
            _estadoPantallas.Limpiar();
            CambioSesion?.Invoke();
        }

        public event Action? SesionVencida;
        public string? AvisoPendiente { get; private set; }

        public void Vencer()
        {
            Cerrar();
            AvisoPendiente = "Tu sesion vencio, ingresa de nuevo.";
            SesionVencida?.Invoke();
        }

        public string? TomarAviso()
        {
            string? aviso = AvisoPendiente;
            AvisoPendiente = null;
            return aviso;
        }
    }
}
