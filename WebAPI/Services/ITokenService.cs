using Modelo;

namespace WebAPI.Services
{
    public interface ITokenService
    {
        string GenerarToken(Usuario pUsuario);
    }
}
