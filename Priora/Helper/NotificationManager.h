//
//  NotificationManager.h
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//

#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>
#import "Task.h"


@interface NotificationManager : NSObject

+ (void)scheduleReminderForTask:(Task *)task;
+ (void)cancelReminderForTask:(NSString *)taskID;

@end
