//
//  AddTaskViewController.h
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//

#import <UIKit/UIKit.h>
#import "TaskListConsumerDelegate.h"
#import "Task.h"
NS_ASSUME_NONNULL_BEGIN

@interface AddTaskViewController : UIViewController
@property (weak, nonatomic) id<TaskListConsumerDelegate> delegate;
@property (weak, nonatomic) Task * currentTask;

@end

NS_ASSUME_NONNULL_END
