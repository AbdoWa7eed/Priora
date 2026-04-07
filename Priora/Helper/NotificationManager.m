//
//  NotificationManager.m
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//

#import "NotificationManager.h"
#import "Task.h"
@implementation NotificationManager

+ (void)scheduleReminderForTask:(Task *)task {
    if (!task.dueDate || [task.dueDate compare:[NSDate date]] == NSOrderedAscending) return;

    UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
    content.title = @"Task Reminder";
    content.body = [NSString stringWithFormat:@"Time to work on: %@", task.title];
    content.sound = [UNNotificationSound defaultSound];

    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *components = [calendar components:(NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitHour | NSCalendarUnitMinute) fromDate:task.dueDate];
    
    UNCalendarNotificationTrigger *trigger = [UNCalendarNotificationTrigger triggerWithDateMatchingComponents:components repeats:NO];
    
    UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:task.taskID content:content trigger:trigger];

    [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request withCompletionHandler:^(NSError * _Nullable error) {
        if (error) NSLog(@"Error scheduling notification: %@", error);
    }];
}

+ (void)cancelReminderForTask:(NSString *)taskID {
    [[UNUserNotificationCenter currentNotificationCenter] removePendingNotificationRequestsWithIdentifiers:@[taskID]];
}

@end
