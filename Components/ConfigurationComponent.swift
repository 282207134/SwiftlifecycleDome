//
//  ConfigurationComponent.swift
//  Swift生命周期组件化项目
//
//  配置管理组件
//  负责应用程序的配置管理，包括环境配置、功能开关等
//

import Foundation

/// 配置管理组件
/// 负责管理应用程序的各种配置：
/// - 环境配置（开发、测试、生产）
/// - 功能开关配置
/// - 第三方服务配置
/// - 用户偏好设置
class ConfigurationComponent: BaseComponent {
    
    // MARK: - 属性
    
    override var lifecyclePhase: LifecyclePhase {
        return .configuration
    }
    
    override var priority: Int {
        return 90 // 高优先级，在初始化后立即执行
    }
    
    /// 应用程序配置
    private var appConfig: AppConfig?
    
    /// 环境类型
    private var environment: EnvironmentType = .development
    
    /// 功能开关配置
    private var featureToggles: [String: Bool] = [:]
    
    /// 第三方服务配置
    private var thirdPartyServices: [String: ServiceConfig] = [:]
    
    // MARK: - 生命周期方法
    
    /// 执行具体的初始化逻辑
    override func performInitialization() -> Bool {
        print("  ⚙️ 开始加载配置...")
        
        // 1. 加载环境配置
        if !loadEnvironmentConfiguration() {
            return false
        }
        
        // 2. 加载功能开关
        if !loadFeatureToggles() {
            return false
        }
        
        // 3. 配置第三方服务
        if !configureThirdPartyServices() {
            return false
        }
        
        // 4. 加载用户偏好设置
        if !loadUserPreferences() {
            return false
        }
        
        // 5. 验证配置完整性
        if !validateConfiguration() {
            return false
        }
        
        print("  ✅ 配置加载完成")
        return true
    }
    
    /// 加载环境配置
    /// - Returns: 加载是否成功
    private func loadEnvironmentConfiguration() -> Bool {
        print("    🌐 加载环境配置...")
        
        // 根据当前构建环境确定运行环境
        #if DEBUG
        environment = .development
        #elseif STAGING
        environment = .staging
        #else
        environment = .production
        #endif
        
        // 加载配置文件
        guard let configPath = Bundle.main.path(forResource: "Config", ofType: "plist"),
              let configData = FileManager.default.contents(atPath: configPath) else {
            log("配置文件加载失败", level: .error)
            return false
        }
        
        do {
            let config = try PropertyListSerialization.propertyList(from: configData, format: nil) as? [String: Any]
            
            appConfig = AppConfig(
                baseURL: config?["BaseURL"] as? String ?? "",
                enableDebugMode: environment == .development,
                enableAnalytics: environment != .development,
                apiTimeout: config?["APITimeout"] as? Double ?? 30.0,
                maxRetries: config?["MaxRetries"] as? Int ?? 3
            )
            
            log("环境配置: \(environment.chineseDescription)")
            log("基础URL: \(appConfig?.baseURL ?? "未配置")")
            log("调试模式: \(appConfig?.enableDebugMode ?? false)")
            
            return true
        } catch {
            log("配置解析失败: \(error.localizedDescription)", level: .error)
            return false
        }
    }
    
    /// 加载功能开关
    /// - Returns: 加载是否成功
    private func loadFeatureToggles() -> Bool {
        print("    🔧 加载功能开关...")
        
        // 默认功能开关配置
        featureToggles = [
            "enableDarkMode": true,
            "enablePushNotifications": true,
            "enableAnalytics": environment != .development,
            "enableCrashReporting": environment == .production,
            "enableOfflineMode": true,
            "enableSocialLogin": false, // 即将推出的功能
            "enableExperimentalFeatures": environment == .development
        ]
        
        // 从配置文件或服务器更新功能开关
        if let appConfig = appConfig {
            // 模拟从远程配置更新功能开关
            log("从远程配置获取功能开关...")
        }
        
        // 输出功能开关状态
        for (feature, enabled) in featureToggles {
            log("功能开关: \(feature) = \(enabled ? "开启" : "关闭")")
        }
        
        return true
    }
    
    /// 配置第三方服务
    /// - Returns: 配置是否成功
    private func configureThirdPartyServices() -> Bool {
        print("    🔌 配置第三方服务...")
        
        // 根据环境配置不同的第三方服务
        switch environment {
        case .development:
            thirdPartyServices = [
                "analytics": ServiceConfig(name: "开发分析服务", enabled: false, endpoint: "dev-analytics.example.com"),
                "crashReporting": ServiceConfig(name: "开发崩溃报告", enabled: false, endpoint: "dev-crash.example.com"),
                "pushNotifications": ServiceConfig(name: "开发推送服务", enabled: true, endpoint: "dev-push.example.com")
            ]
            
        case .staging:
            thirdPartyServices = [
                "analytics": ServiceConfig(name: "测试分析服务", enabled: true, endpoint: "staging-analytics.example.com"),
                "crashReporting": ServiceConfig(name: "测试崩溃报告", enabled: true, endpoint: "staging-crash.example.com"),
                "pushNotifications": ServiceConfig(name: "测试推送服务", enabled: true, endpoint: "staging-push.example.com")
            ]
            
        case .production:
            thirdPartyServices = [
                "analytics": ServiceConfig(name: "生产分析服务", enabled: true, endpoint: "analytics.example.com"),
                "crashReporting": ServiceConfig(name: "生产崩溃报告", enabled: true, endpoint: "crash.example.com"),
                "pushNotifications": ServiceConfig(name: "生产推送服务", enabled: true, endpoint: "push.example.com")
            ]
        }
        
        // 输出第三方服务配置
        for (key, service) in thirdPartyServices {
            log("第三方服务: \(service.name) - \(service.endpoint) (\(service.enabled ? "已启用" : "已禁用"))")
        }
        
        return true
    }
    
    /// 加载用户偏好设置
    /// - Returns: 加载是否成功
    private func loadUserPreferences() -> Bool {
        print("    👤 加载用户偏好设置...")
        
        let userDefaults = UserDefaults.standard
        
        // 加载语言设置
        let language = userDefaults.string(forKey: "PreferredLanguage") ?? "zh-CN"
        log("用户语言设置: \(language)")
        
        // 加载主题设置
        let theme = userDefaults.string(forKey: "PreferredTheme") ?? "auto"
        log("用户主题设置: \(theme)")
        
        // 加载通知设置
        let notificationsEnabled = userDefaults.bool(forKey: "NotificationsEnabled")
        log("通知设置: \(notificationsEnabled ? "已启用" : "已禁用")")
        
        return true
    }
    
    /// 验证配置完整性
    /// - Returns: 验证是否通过
    private func validateConfiguration() -> Bool {
        print("    ✅ 验证配置完整性...")
        
        // 验证基础配置
        guard let config = appConfig, !config.baseURL.isEmpty else {
            log("基础URL配置缺失", level: .error)
            return false
        }
        
        // 验证关键功能开关
        let criticalFeatures = ["enableDarkMode", "enablePushNotifications"]
        for feature in criticalFeatures {
            if featureToggles[feature] == nil {
                log("关键功能开关缺失: \(feature)", level: .error)
                return false
            }
        }
        
        // 验证第三方服务配置
        for (key, service) in thirdPartyServices {
            if service.enabled && service.endpoint.isEmpty {
                log("第三方服务端点缺失: \(key)", level: .warning)
            }
        }
        
        log("配置验证通过")
        return true
    }
    
    /// 执行清理操作
    override func performCleanup() {
        print("  🧹 清理配置管理组件...")
        
        appConfig = nil
        featureToggles.removeAll()
        thirdPartyServices.removeAll()
        
        log("配置管理组件清理完成")
    }
    
    // MARK: - 公共接口
    
    /// 获取应用程序配置
    /// - Returns: 应用程序配置
    func getAppConfig() -> AppConfig? {
        return appConfig
    }
    
    /// 检查功能开关状态
    /// - Parameter feature: 功能名称
    /// - Returns: 功能是否启用
    func isFeatureEnabled(_ feature: String) -> Bool {
        return featureToggles[feature] ?? false
    }
    
    /// 获取第三方服务配置
    /// - Parameter serviceKey: 服务键名
    /// - Returns: 服务配置
    func getServiceConfig(for serviceKey: String) -> ServiceConfig? {
        return thirdPartyServices[serviceKey]
    }
}

/// 环境类型枚举
enum EnvironmentType: String, CaseIterable {
    case development = "development"
    case staging = "staging"
    case production = "production"
    
    /// 获取环境的中文描述
    var chineseDescription: String {
        switch self {
        case .development:
            return "开发环境"
        case .staging:
            return "测试环境"
        case .production:
            return "生产环境"
        }
    }
}

/// 第三方服务配置结构体
struct ServiceConfig {
    let name: String
    let enabled: Bool
    let endpoint: String
    let apiKey: String? // 实际项目中可能需要API密钥
}