using System.Text.Json;

namespace JMCarsWeb.Services
{
    internal static class ErrorHelper
    {
        internal static async Task<string> LeerMensajeError(HttpResponseMessage pRespuesta, string pMensajePorDefecto)
        {
            try
            {
                string texto = await pRespuesta.Content.ReadAsStringAsync();
                using JsonDocument documento = JsonDocument.Parse(texto);
                JsonElement raiz = documento.RootElement;

                if (raiz.ValueKind != JsonValueKind.Object)
                {
                    return pMensajePorDefecto;
                }

                string? mensaje = BuscarTexto(raiz, "error") ?? BuscarTexto(raiz, "mensaje");
                if (!string.IsNullOrWhiteSpace(mensaje))
                {
                    return mensaje;
                }

                foreach (JsonProperty propiedad in raiz.EnumerateObject())
                {
                    if (string.Equals(propiedad.Name, "errors", StringComparison.OrdinalIgnoreCase)
                        && propiedad.Value.ValueKind == JsonValueKind.Object)
                    {
                        foreach (JsonProperty campo in propiedad.Value.EnumerateObject())
                        {
                            if (campo.Value.ValueKind == JsonValueKind.Array && campo.Value.GetArrayLength() > 0)
                            {
                                string? primero = campo.Value[0].GetString();
                                if (!string.IsNullOrWhiteSpace(primero))
                                {
                                    return primero;
                                }
                            }
                        }
                    }
                }

                return pMensajePorDefecto;
            }
            catch (Exception)
            {
                return pMensajePorDefecto;
            }
        }
        private static string? BuscarTexto(JsonElement pObjeto, string pClave)
        {
            foreach (JsonProperty propiedad in pObjeto.EnumerateObject())
            {
                if (string.Equals(propiedad.Name, pClave, StringComparison.OrdinalIgnoreCase) && propiedad.Value.ValueKind == JsonValueKind.String)
                {
                    return propiedad.Value.GetString();
                }
            }
            return null;
        }
    }
}
