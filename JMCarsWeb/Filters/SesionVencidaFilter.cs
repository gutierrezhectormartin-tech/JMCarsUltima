using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace JMCarsWeb.Filters
{
    public class SesionVencidaFilter : IActionFilter
    {
        public void OnActionExecuting(ActionExecutingContext context)
        {
        }

        public void OnActionExecuted(ActionExecutedContext context)
        {
            if (context.HttpContext.Items.ContainsKey("SesionVencida"))
            {
                context.HttpContext.Session.Clear();

                if (context.Controller is Controller controlador)
                {
                    controlador.TempData["Error"] = "Tu sesion vencio, debes loguearte nuevamente";
                }
                context.Result = new RedirectToActionResult("Index", "Login", null);
            }
        }
    }
}
