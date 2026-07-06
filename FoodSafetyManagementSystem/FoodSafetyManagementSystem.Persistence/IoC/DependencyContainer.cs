using FoodSafetyManagementSystem.Persistence.Services.AuthService;
using FoodSafetyManagementSystem.Persistence.Services.AssetService;
using FoodSafetyManagementSystem.Persistence.Services.CmmsMasterDataService;
using FoodSafetyManagementSystem.Persistence.Services.ContractorMonitoringService;
using FoodSafetyManagementSystem.Persistence.Services.DashboardService;
using FoodSafetyManagementSystem.Persistence.Services.DowntimeLogService;
using FoodSafetyManagementSystem.Persistence.Services.FailureCodeService;
using FoodSafetyManagementSystem.Persistence.Services.KpiService;
using FoodSafetyManagementSystem.Persistence.Services.MachineTroubleService;
using FoodSafetyManagementSystem.Persistence.Services.PreventiveScheduleService;
using FoodSafetyManagementSystem.Persistence.Services.PreventiveService;
using FoodSafetyManagementSystem.Persistence.Services.ProblemReportService;
using FoodSafetyManagementSystem.Persistence.Services.RootCauseService;
using FoodSafetyManagementSystem.Persistence.Services.SparepartService;
using FoodSafetyManagementSystem.Persistence.Services.SparepartOrderService;
using FoodSafetyManagementSystem.Persistence.Services.SparePartLifecycleService;
using FoodSafetyManagementSystem.Persistence.Services.TelegramService;
using FoodSafetyManagementSystem.Persistence.Services.UserService;
using FoodSafetyManagementSystem.Persistence.Services.WorkOrderService;
using FoodSafetyManagementSystem.Persistence.Services.WorkOrderSparepartService;
using FoodSafetyManagementSystem.Repository.AuthRepository;
using FoodSafetyManagementSystem.Repository.AssetRepository;
using FoodSafetyManagementSystem.Repository.CmmsMasterDataRepository;
using FoodSafetyManagementSystem.Repository.ContractorMonitoringRepository;
using FoodSafetyManagementSystem.Repository.DashboardRepository;
using FoodSafetyManagementSystem.Repository.DowntimeLogRepository;
using FoodSafetyManagementSystem.Repository.FailureCodeRepository;
using FoodSafetyManagementSystem.Repository.KpiRepository;
using FoodSafetyManagementSystem.Repository.MachineTroubleRepository;
using FoodSafetyManagementSystem.Repository.PreventiveScheduleRepository;
using FoodSafetyManagementSystem.Repository.PreventiveRepository;
using FoodSafetyManagementSystem.Repository.ProblemReportRepository;
using FoodSafetyManagementSystem.Repository.RootCauseRepository;
using FoodSafetyManagementSystem.Repository.SparepartRepository;
using FoodSafetyManagementSystem.Repository.SparepartOrderRepository;
using FoodSafetyManagementSystem.Repository.SparePartLifecycleRepository;
using FoodSafetyManagementSystem.Repository.UserRepository;
using FoodSafetyManagementSystem.Repository.WorkOrderRepository;
using FoodSafetyManagementSystem.Repository.WorkOrderSparepartRepository;
using Microsoft.Extensions.DependencyInjection;

namespace FoodSafetyManagementSystem.Persistence.IoC
{
    public static class DependencyContainer
    {
        public static void AddIoCService(this IServiceCollection services)
        {
            services.AddScoped<IAssetService, AssetService>();
            services.AddScoped<IAuthService, AuthService>();
            services.AddScoped<ICmmsMasterDataService, CmmsMasterDataService>();
            services.AddScoped<IUserService, UserService>();
            services.AddScoped<IWorkOrderService, WorkOrderService>();
            services.AddScoped<IWorkOrderSparepartService, WorkOrderSparepartService>();
            services.AddScoped<IContractorMonitoringService, ContractorMonitoringService>();
            services.AddScoped<IPreventiveScheduleService, PreventiveScheduleService>();
            services.AddScoped<IDowntimeLogService, DowntimeLogService>();
            services.AddScoped<ISparepartService, SparepartService>();
            services.AddScoped<ISparepartOrderService, SparepartOrderService>();
            services.AddScoped<ISparePartLifecycleService, SparePartLifecycleService>();
            services.AddScoped<IFailureCodeService, FailureCodeService>();
            services.AddScoped<IRootCauseService, RootCauseService>();
            services.AddScoped<IKpiService, KpiService>();
            services.AddScoped<IDashboardService, DashboardService>();
            services.AddScoped<IPreventiveService, PreventiveService>();
            services.AddScoped<IMachineTroubleService, MachineTroubleService>();
            services.AddScoped<IProblemReportService, ProblemReportService>();
            services.AddScoped<ITelegramNotificationService, TelegramNotificationService>();

            services.AddScoped<IAssetRepository, AssetRepository>();
            services.AddScoped<IAuthRepository, AuthRepository>();
            services.AddScoped<ICmmsMasterDataRepository, CmmsMasterDataRepository>();
            services.AddScoped<IUserRepository, UserRepository>();
            services.AddScoped<IWorkOrderRepository, WorkOrderRepository>();
            services.AddScoped<IWorkOrderSparepartRepository, WorkOrderSparepartRepository>();
            services.AddScoped<IContractorMonitoringRepository, ContractorMonitoringRepository>();
            services.AddScoped<IPreventiveScheduleRepository, PreventiveScheduleRepository>();
            services.AddScoped<IDowntimeLogRepository, DowntimeLogRepository>();
            services.AddScoped<ISparepartRepository, SparepartRepository>();
            services.AddScoped<ISparepartOrderRepository, SparepartOrderRepository>();
            services.AddScoped<ISparePartLifecycleRepository, SparePartLifecycleRepository>();
            services.AddScoped<IFailureCodeRepository, FailureCodeRepository>();
            services.AddScoped<IRootCauseRepository, RootCauseRepository>();
            services.AddScoped<IKpiRepository, KpiRepository>();
            services.AddScoped<IDashboardRepository, DashboardRepository>();
            services.AddScoped<IPreventiveRepository, PreventiveRepository>();
            services.AddScoped<IMachineTroubleRepository, MachineTroubleRepository>();
            services.AddScoped<IProblemReportRepository, ProblemReportRepository>();
        }
    }
}
