using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Modelo;
using Microsoft.Data.SqlClient;
using Persistencia.Interfaces;

namespace Persistencia
{
    public class PersistenciaEscribano : IPersistenciaEscribano
    {
        public void Registrar(Escribano pEscribano)
        {
            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());

            SqlCommand oComando = new SqlCommand("sp_Usuario_RegistrarEscribano", oConexion);

            oComando.CommandType = CommandType.StoredProcedure;

            SqlParameter _nombre = new SqlParameter("@NombreCompleto", pEscribano.NombreCompleto);

            SqlParameter _telefono = new SqlParameter("@Telefono", pEscribano.Telefono);

            SqlParameter _email = new SqlParameter("@Email", pEscribano.Email);

            SqlParameter _pass = new SqlParameter("@Contrasena", pEscribano.Contrasena);

            SqlParameter _numCaja = new SqlParameter("@NumCajaProf", pEscribano.NumeroCaja);

            SqlParameter _direccion = new SqlParameter("@DireccionEstudio", pEscribano.Direccion);

            SqlParameter _fecha = new SqlParameter("@FechaAceptacionTerminos", pEscribano.FechaAceptacionTerminos ?? (object)DateTime.Now);

            oComando.Parameters.Add(_nombre);
            oComando.Parameters.Add(_telefono);
            oComando.Parameters.Add(_email);
            oComando.Parameters.Add(_pass);
            oComando.Parameters.Add(_numCaja);
            oComando.Parameters.Add(_direccion);
            oComando.Parameters.Add(_fecha);

            try
            {
                oConexion.Open();

                oComando.ExecuteNonQuery();
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }

        public Escribano ObtenerPorId(int pIdUsuario)
        {
            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());

            SqlCommand oComando = new SqlCommand("sp_Escribano_ObtenerPorId", oConexion);

            oComando.CommandType = CommandType.StoredProcedure;

            SqlParameter _id = new SqlParameter("@IdUsuario", pIdUsuario);

            oComando.Parameters.Add(_id);

            try
            {
                oConexion.Open();

                SqlDataReader lector =
                    oComando.ExecuteReader();

                if (lector.Read())
                {
                    int id = Convert.ToInt32(lector["IdUsuario"]);

                    string nombre = lector["NombreCompleto"].ToString() ?? string.Empty;

                    string telefono = lector["Telefono"].ToString() ?? string.Empty;

                    string email = lector["Email"].ToString() ?? string.Empty;

                    bool estado = Convert.ToBoolean(lector["Estado"]);

                    string numCaja = lector["NumCajaProf"].ToString() ?? string.Empty;

                    string direccion = lector["DireccionEstudio"].ToString() ?? string.Empty;

                    DateTime? fechaAceptacion = lector["FechaAceptacionTerminos"] == DBNull.Value ? null : Convert.ToDateTime(lector["FechaAceptacionTerminos"]);

                    Escribano unEscribano = new Escribano(id, nombre, telefono, email, "", estado,
                    Rol.Escribano, fechaAceptacion, numCaja, direccion);

                    unEscribano.Pendiente = Convert.ToBoolean(lector["Pendiente"]);

                    return unEscribano;
                }

                return null;
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }

        public void ActualizarPerfil(Escribano pEscribano)
        {

            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());

            SqlCommand oComandoUsuario = new SqlCommand("sp_Usuario_ActualizarPerfil", oConexion);

            oComandoUsuario.CommandType = CommandType.StoredProcedure;

            SqlParameter _idU = new SqlParameter("@IdUsuario", pEscribano.IdUsuario);

            SqlParameter _nombre = new SqlParameter("@NombreCompleto", pEscribano.NombreCompleto);

            SqlParameter _telefono = new SqlParameter("@Telefono", pEscribano.Telefono);

            SqlParameter _email = new SqlParameter("@Email", pEscribano.Email);

            oComandoUsuario.Parameters.Add(_idU);
            oComandoUsuario.Parameters.Add(_nombre);
            oComandoUsuario.Parameters.Add(_telefono);
            oComandoUsuario.Parameters.Add(_email);

            SqlCommand oComandoEscribano = new SqlCommand("sp_Escribano_ActualizarDatos", oConexion);

            oComandoEscribano.CommandType = CommandType.StoredProcedure;

            SqlParameter _idE = new SqlParameter("@IdUsuario", pEscribano.IdUsuario);

            SqlParameter _numCaja = new SqlParameter("@NumCajaProf", pEscribano.NumeroCaja);

            SqlParameter _direccion = new SqlParameter("@DireccionEstudio", pEscribano.Direccion);

            oComandoEscribano.Parameters.Add(_idE);
            oComandoEscribano.Parameters.Add(_numCaja);
            oComandoEscribano.Parameters.Add(_direccion);

            try
            {
                oConexion.Open();

                oComandoUsuario.ExecuteNonQuery();
                oComandoEscribano.ExecuteNonQuery();
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }

        public void Inactivar(int pIdUsuario)
        {

            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());

            SqlCommand oComando = new SqlCommand("sp_Admin_SetEstadoUsuario", oConexion);

            oComando.CommandType = CommandType.StoredProcedure;

            SqlParameter _id = new SqlParameter("@Id", pIdUsuario);

            SqlParameter _estado = new SqlParameter("@Estado", false);

            oComando.Parameters.Add(_id);
            oComando.Parameters.Add(_estado);

            try
            {
                oConexion.Open();

                oComando.ExecuteNonQuery();
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }

        public List<Escribano> ListarActivos()
        {
            List<Escribano> lista = new List<Escribano>();

            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());

            SqlCommand oComando = new SqlCommand("sp_Escribano_ListarActivos", oConexion);

            oComando.CommandType = CommandType.StoredProcedure;

            try
            {
                oConexion.Open();

                SqlDataReader lector = oComando.ExecuteReader();

                while (lector.Read())
                {
                    Escribano unEscribano = new Escribano(
                        Convert.ToInt32(lector["IdUsuario"]),
                        lector["NombreCompleto"].ToString() ?? string.Empty,
                        "", "", "", true, Rol.Escribano, null,
                        lector["NumCajaProf"].ToString() ?? string.Empty,
                        lector["DireccionEstudio"].ToString() ?? string.Empty);

                    lista.Add(unEscribano);
                }

                lector.Close();

                return lista;
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }

        public void Activar(int pIdUsuario)
        {

            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());

            SqlCommand oComando = new SqlCommand("sp_Admin_SetEstadoUsuario", oConexion);

            oComando.CommandType = CommandType.StoredProcedure;

            SqlParameter _id = new SqlParameter("@Id", pIdUsuario);

            SqlParameter _estado = new SqlParameter("@Estado", true);

            oComando.Parameters.Add(_id);
            oComando.Parameters.Add(_estado);

            try
            {
                oConexion.Open();

                oComando.ExecuteNonQuery();
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }

        public List<Escribano> ListarTodos()
        {
            List<Escribano> lista = new List<Escribano>();

            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());

            SqlCommand oComando = new SqlCommand("sp_Escribano_ListarTodos", oConexion);

            oComando.CommandType = CommandType.StoredProcedure;

            try
            {
                oConexion.Open();

                SqlDataReader lector = oComando.ExecuteReader();

                while (lector.Read())
                {
                    DateTime? fechaAceptacion = lector["FechaAceptacionTerminos"] == DBNull.Value ? null : Convert.ToDateTime(lector["FechaAceptacionTerminos"]);

                    Escribano unEscribano = new Escribano(
                        Convert.ToInt32(lector["IdUsuario"]),
                        lector["NombreCompleto"].ToString() ?? string.Empty,
                        lector["Telefono"].ToString() ?? string.Empty,
                        lector["Email"].ToString() ?? string.Empty,
                        "", Convert.ToBoolean(lector["Estado"]), Rol.Escribano, fechaAceptacion,
                        lector["NumCajaProf"].ToString() ?? string.Empty,
                        lector["DireccionEstudio"].ToString() ?? string.Empty);
                        unEscribano.Pendiente = Convert.ToBoolean(lector["Pendiente"]);

                    lista.Add(unEscribano);
                }

                lector.Close();

                return lista;
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }

        public bool TieneOperacionesEnCurso(int pIdUsuario)
        {
            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());

            SqlCommand oComando = new SqlCommand("sp_Escribano_TieneOperacionesEnCurso", oConexion);

            oComando.CommandType = CommandType.StoredProcedure;

            SqlParameter _id = new SqlParameter("@IdUsuario", pIdUsuario);

            oComando.Parameters.Add(_id);

            try
            {
                oConexion.Open();

                int cantidad = Convert.ToInt32(oComando.ExecuteScalar());

                return cantidad > 0;
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }

        public void Aprobar(int pIdUsuario)
        {
            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());
            SqlCommand oComando = new SqlCommand("sp_Escribano_Aprovar", oConexion);
            oComando.CommandType = CommandType.StoredProcedure;
            oComando.Parameters.AddWithValue("@IdUsuario", pIdUsuario);

            try
            {
                oConexion.Open();
                oComando.ExecuteNonQuery();
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }
        public void Rechazar(int pIdUsuario)
        {
            SqlConnection oConexion = new SqlConnection(Conexion.GetConexion());
            SqlCommand oComando = new SqlCommand("sp_Escribano_Rechazar", oConexion);
            oComando.CommandType = CommandType.StoredProcedure;
            oComando.Parameters.AddWithValue("@IdUsuario", pIdUsuario);

            try
            {
                oConexion.Open();
                oComando.ExecuteNonQuery();
            }
            catch (Exception ex)
            {
                throw;
            }
            finally
            {
                oConexion.Close();
            }
        }
    }
}
